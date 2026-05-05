import AppKit
import Carbon
import Foundation

final class TextExpansionService: @unchecked Sendable {
    var snippetsProvider: () -> [Snippet] = { [] }
    var settingsProvider: () -> AppSettings = { AppSettings() }
    var onStatusChanged: ((String) -> Void)?
    var onProgrammaticPaste: (() -> Void)?

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var typedBuffer = ""
    private let maxBufferLength = 80
    private var isReplacing = false
    private var clipboardSnapshotBeforeExpansion: PasteboardSnapshot?

    static func currentPermissions() -> TextReplacementPermissions {
        TextReplacementPermissions(
            canWatchTyping: CGPreflightListenEventAccess(),
            canPasteIntoApps: AXIsProcessTrusted()
        )
    }

    @discardableResult
    static func requestPermissions() -> TextReplacementPermissions {
        let promptKey = "AXTrustedCheckOptionPrompt" as CFString
        let options = [promptKey: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
        _ = CGRequestListenEventAccess()
        return currentPermissions()
    }

    func start() {
        stop()

        let permissions = Self.currentPermissions()
        guard permissions.canWatchTyping else {
            onStatusChanged?("Text replacement needs Input Monitoring permission")
            return
        }

        let mask = (1 << CGEventType.keyDown.rawValue)
        let pointer = Unmanaged.passUnretained(self).toOpaque()
        eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: CGEventMask(mask),
            callback: { _, type, event, refcon in
                guard let refcon else { return Unmanaged.passUnretained(event) }
                let service = Unmanaged<TextExpansionService>.fromOpaque(refcon).takeUnretainedValue()
                service.handle(type: type, event: event)
                return Unmanaged.passUnretained(event)
            },
            userInfo: pointer
        )

        guard let eventTap else {
            onStatusChanged?("Text replacement needs macOS permission")
            return
        }

        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        if let runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        CGEvent.tapEnable(tap: eventTap, enable: true)
        onStatusChanged?(permissions.canPasteIntoApps ? "Text replacement is watching for shortcuts" : "Text replacement needs Accessibility permission to paste")
    }

    func stop() {
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        runLoopSource = nil
        eventTap = nil
        typedBuffer = ""
    }

    private func handle(type: CGEventType, event: CGEvent) {
        guard type == .keyDown, !isReplacing else {
            return
        }

        let settings = settingsProvider()
        guard settings.expansionEnabled else {
            typedBuffer = ""
            return
        }

        if let activeApp = NSWorkspace.shared.frontmostApplication?.localizedName,
           settings.excludedApps.contains(where: { $0.caseInsensitiveCompare(activeApp) == .orderedSame }) {
            typedBuffer = ""
            return
        }

        let keyCode = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))
        if keyCode == CGKeyCode(kVK_Delete) {
            if !typedBuffer.isEmpty {
                typedBuffer.removeLast()
            }
            return
        }
        if keyCode == CGKeyCode(kVK_Escape) || keyCode == CGKeyCode(kVK_Return) || keyCode == CGKeyCode(kVK_Tab) {
            typedBuffer = ""
            return
        }
        if keyCode == CGKeyCode(kVK_Space) {
            typedBuffer.append(" ")
            trimBuffer()
            return
        }

        guard let character = character(for: event, keyCode: keyCode) else {
            return
        }
        typedBuffer.append(character)
        trimBuffer()
        expandIfNeeded()
    }

    private func character(for event: CGEvent, keyCode: CGKeyCode) -> String? {
        let flags = event.flags
        let shifted = flags.contains(.maskShift)

        if let mapped = KeyCodeMap.character(for: keyCode, shifted: shifted) {
            return mapped
        }

        var length = 0
        var chars = [UniChar](repeating: 0, count: 4)
        event.keyboardGetUnicodeString(maxStringLength: 4, actualStringLength: &length, unicodeString: &chars)
        guard length > 0 else {
            return nil
        }
        return String(utf16CodeUnits: chars, count: length)
    }

    private func trimBuffer() {
        if typedBuffer.count > maxBufferLength {
            typedBuffer = String(typedBuffer.suffix(maxBufferLength))
        }
    }

    private func expandIfNeeded() {
        let snippets = snippetsProvider()
            .filter { $0.isEnabled && !$0.trigger.isEmpty && !$0.body.isEmpty }
            .sorted { $0.trigger.count > $1.trigger.count }

        guard let match = snippets.first(where: { typedBuffer.hasSuffix($0.trigger) }) else {
            return
        }

        guard AXIsProcessTrusted() else {
            typedBuffer = ""
            onStatusChanged?("Shortcut seen, but Accessibility permission is needed to paste")
            return
        }

        isReplacing = true
        let triggerLength = match.trigger.count
        let body = match.body
        clipboardSnapshotBeforeExpansion = PasteboardSnapshot.capture(from: .general)
        typedBuffer = ""
        onProgrammaticPaste?()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self else { return }
            self.deleteCharacters(count: triggerLength)
            self.paste(text: body)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
                guard let self else { return }
                self.clipboardSnapshotBeforeExpansion?.restore(to: .general)
                self.clipboardSnapshotBeforeExpansion = nil
                self.isReplacing = false
                self.onStatusChanged?("Expanded \(match.trigger)")
            }
        }
    }

    private func deleteCharacters(count: Int) {
        for _ in 0..<count {
            postKey(keyCode: CGKeyCode(kVK_Delete), flags: [])
        }
    }

    private func paste(text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)

        let source = CGEventSource(stateID: .hidSystemState)
        let down = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: true)
        down?.flags = .maskCommand
        let up = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: false)
        up?.flags = .maskCommand
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }

    private func postKey(keyCode: CGKeyCode, flags: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)
        let down = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
        down?.flags = flags
        let up = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)
        up?.flags = flags
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }
}

struct TextReplacementPermissions {
    let canWatchTyping: Bool
    let canPasteIntoApps: Bool

    var summary: String {
        switch (canWatchTyping, canPasteIntoApps) {
        case (true, true):
            return "Ready"
        case (false, true):
            return "Needs Input Monitoring"
        case (true, false):
            return "Needs Accessibility"
        case (false, false):
            return "Needs Input Monitoring and Accessibility"
        }
    }

    var detail: String {
        "Input Monitoring: \(canWatchTyping ? "Allowed" : "Not allowed") · Accessibility: \(canPasteIntoApps ? "Allowed" : "Not allowed")"
    }
}

private struct PasteboardSnapshot {
    let items: [[NSPasteboard.PasteboardType: Data]]

    static func capture(from pasteboard: NSPasteboard) -> PasteboardSnapshot {
        let capturedItems: [[NSPasteboard.PasteboardType: Data]] = pasteboard.pasteboardItems?.map { item in
            var values: [NSPasteboard.PasteboardType: Data] = [:]
            for type in item.types {
                if let data = item.data(forType: type) {
                    values[type] = data
                }
            }
            return values
        } ?? []
        return PasteboardSnapshot(items: capturedItems)
    }

    func restore(to pasteboard: NSPasteboard) {
        guard !items.isEmpty else {
            return
        }
        let restoredItems = items.map { values in
            let item = NSPasteboardItem()
            for (type, data) in values {
                item.setData(data, forType: type)
            }
            return item
        }
        pasteboard.clearContents()
        pasteboard.writeObjects(restoredItems)
    }
}
