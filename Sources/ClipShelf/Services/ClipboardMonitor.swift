import AppKit
import Foundation

final class ClipboardMonitor: @unchecked Sendable {
    var onItemCaptured: ((ClipboardItem) -> Void)?
    var onStatusChanged: ((String) -> Void)?

    private let storage: AppStorageService
    private var timer: Timer?
    private var lastChangeCount: Int
    private var ignoreUntil = Date.distantPast

    var settingsProvider: () -> AppSettings = { AppSettings() }

    init(storage: AppStorageService) {
        self.storage = storage
        lastChangeCount = NSPasteboard.general.changeCount
    }

    func start() {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] _ in
            self?.poll()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func ignoreProgrammaticPaste(for seconds: TimeInterval = 1.5) {
        ignoreUntil = Date().addingTimeInterval(seconds)
    }

    private func poll() {
        guard Date() > ignoreUntil else {
            lastChangeCount = NSPasteboard.general.changeCount
            return
        }

        let pasteboard = NSPasteboard.general
        guard pasteboard.changeCount != lastChangeCount else {
            return
        }
        lastChangeCount = pasteboard.changeCount

        let settings = settingsProvider()
        guard settings.captureEnabled else {
            onStatusChanged?("Capture is paused")
            return
        }
        if let activeApp = NSWorkspace.shared.frontmostApplication?.localizedName,
           settings.excludedApps.contains(where: { $0.caseInsensitiveCompare(activeApp) == .orderedSame }) {
            onStatusChanged?("Skipped \(activeApp)")
            return
        }

        guard let item = makeItem(from: pasteboard, settings: settings) else {
            return
        }
        onItemCaptured?(item)
    }

    private func makeItem(from pasteboard: NSPasteboard, settings: AppSettings) -> ClipboardItem? {
        if let fileURLs = pasteboard.readObjects(forClasses: [NSURL.self]) as? [URL],
           !fileURLs.isEmpty,
           fileURLs.allSatisfy({ $0.isFileURL }) {
            let paths = fileURLs.map(\.path)
            return ClipboardItem(
                kind: .files,
                title: SmartTitleService.title(forFiles: paths),
                preview: paths.map { URL(fileURLWithPath: $0).lastPathComponent }.joined(separator: ", "),
                filePaths: paths
            )
        }

        if let string = pasteboard.string(forType: .string),
           !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            if settings.skipLikelySecrets, SensitiveContentDetector.looksSensitive(string) {
                onStatusChanged?("Skipped likely private text")
                return nil
            }

            let trimmed = string.trimmedForPreview
            let kind: ClipboardKind = URL(string: string.trimmingCharacters(in: .whitespacesAndNewlines))?.scheme == nil ? .text : .url
            return ClipboardItem(
                kind: kind,
                title: SmartTitleService.title(forText: string, kind: kind),
                preview: trimmed,
                text: string
            )
        }

        if let image = NSImage(pasteboard: pasteboard),
            let filename = storage.saveImage(image) {
            let title = SmartTitleService.title(forImage: image)
            return ClipboardItem(
                kind: .image,
                title: title,
                preview: "\(Int(image.size.width)) x \(Int(image.size.height)) image",
                imageFilename: filename
            )
        }

        return nil
    }
}
