import AppKit
import Foundation

@MainActor
final class ClipShelfStore: ObservableObject {
    @Published var clipboardItems: [ClipboardItem]
    @Published var snippets: [Snippet]
    @Published var settings: AppSettings
    @Published var searchText = ""
    @Published var selectedItemID: ClipboardItem.ID?
    @Published var selectedItemIDs: Set<ClipboardItem.ID> = []
    @Published var selectedSnippetID: Snippet.ID?
    @Published var statusMessage = "Ready"
    @Published var permissionStatus = TextExpansionService.currentPermissions()

    let storage: AppStorageService
    let clipboardMonitor: ClipboardMonitor
    let textExpansionService: TextExpansionService

    init(
        storage: AppStorageService = AppStorageService(),
        clipboardMonitor: ClipboardMonitor? = nil,
        textExpansionService: TextExpansionService = TextExpansionService()
    ) {
        self.storage = storage
        self.clipboardItems = storage.loadClipboardItems()
        self.snippets = storage.loadSnippets()
        self.settings = storage.loadSettings()
        self.clipboardMonitor = clipboardMonitor ?? ClipboardMonitor(storage: storage)
        self.textExpansionService = textExpansionService

        configureServices()
        pruneExpiredItems()
    }

    var filteredClipboardItems: [ClipboardItem] {
        filtered(clipboardItems)
    }

    var pinnedClipboardItems: [ClipboardItem] {
        filtered(clipboardItems.filter(\.isPinned))
    }

    var filteredSnippets: [Snippet] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else {
            return snippets
        }
        return snippets.filter {
            $0.title.lowercased().contains(query)
            || $0.trigger.lowercased().contains(query)
            || $0.body.lowercased().contains(query)
            || $0.tags.joined(separator: " ").lowercased().contains(query)
        }
    }

    var selectedItem: ClipboardItem? {
        if let firstSelectedID = selectedItemIDs.first {
            return clipboardItems.first { $0.id == firstSelectedID } ?? filteredClipboardItems.first
        }
        guard let selectedItemID else {
            return filteredClipboardItems.first
        }
        return clipboardItems.first { $0.id == selectedItemID } ?? filteredClipboardItems.first
    }

    var selectedClipboardItems: [ClipboardItem] {
        clipboardItems.filter { selectedItemIDs.contains($0.id) }
    }

    var selectedSnippet: Snippet? {
        guard let selectedSnippetID else {
            return filteredSnippets.first
        }
        return snippets.first { $0.id == selectedSnippetID } ?? filteredSnippets.first
    }

    func start() {
        refreshPermissionStatus()
        clipboardMonitor.start()
        textExpansionService.start()
    }

    func stop() {
        clipboardMonitor.stop()
        textExpansionService.stop()
    }

    func saveSettings() {
        storage.saveSettings(settings)
        statusMessage = settings.captureEnabled ? "Clipboard capture is on" : "Clipboard capture is paused"
    }

    func toggleCapture() {
        settings.captureEnabled.toggle()
        saveSettings()
    }

    func toggleExpansion() {
        settings.expansionEnabled.toggle()
        saveSettings()
        if settings.expansionEnabled {
            textExpansionService.start()
        } else {
            textExpansionService.stop()
        }
    }

    func addClipboardItem(_ item: ClipboardItem) {
        if let existingIndex = clipboardItems.firstIndex(where: { $0.fingerprint == item.fingerprint }) {
            var updated = clipboardItems.remove(at: existingIndex)
            updated.copiedAt = Date()
            clipboardItems.insert(updated, at: 0)
        } else {
            clipboardItems.insert(item, at: 0)
        }
        pruneExpiredItems()
        persistClipboard()
        statusMessage = "Saved \(item.kind.label.lowercased())"
    }

    func deleteClipboardItems(at offsets: IndexSet, in source: [ClipboardItem]) {
        let ids = offsets.map { source[$0].id }
        clipboardItems.removeAll { ids.contains($0.id) }
        selectedItemIDs.subtract(ids)
        persistClipboard()
    }

    func deleteClipboardItem(_ item: ClipboardItem) {
        clipboardItems.removeAll { $0.id == item.id }
        selectedItemIDs.remove(item.id)
        persistClipboard()
    }

    func deleteSelectedClipboardItems() {
        guard !selectedItemIDs.isEmpty else {
            return
        }
        let count = selectedItemIDs.count
        clipboardItems.removeAll { selectedItemIDs.contains($0.id) }
        selectedItemIDs.removeAll()
        persistClipboard()
        statusMessage = "Deleted \(count) selected item\(count == 1 ? "" : "s")"
    }

    func selectAllClipboardItems(in source: [ClipboardItem]) {
        selectedItemIDs = Set(source.map(\.id))
        statusMessage = "Selected \(selectedItemIDs.count) item\(selectedItemIDs.count == 1 ? "" : "s")"
    }

    func clearClipboardSelection() {
        selectedItemIDs.removeAll()
        statusMessage = "Selection cleared"
    }

    func clearClipboardHistory() {
        clipboardItems.removeAll()
        persistClipboard()
        statusMessage = "Clipboard history cleared"
    }

    func moveClipboardItems(from source: IndexSet, to destination: Int, in visibleItems: [ClipboardItem]) {
        let movedIDs = source.map { visibleItems[$0].id }
        var reorderedVisibleIDs = visibleItems.map(\.id)
        reorderedVisibleIDs.move(fromOffsets: source, toOffset: destination)

        let oldItems = clipboardItems
        let visibleIDSet = Set(reorderedVisibleIDs)
        var nextVisibleIndex = 0
        clipboardItems = oldItems.map { item in
            guard visibleIDSet.contains(item.id),
                  let replacementID = reorderedVisibleIDs[safe: nextVisibleIndex],
                  let replacement = oldItems.first(where: { $0.id == replacementID })
            else {
                return item
            }
            nextVisibleIndex += 1
            return replacement
        }

        selectedItemIDs = Set(movedIDs)
        persistClipboard()
        statusMessage = "Clipboard order updated"
    }

    func togglePin(_ item: ClipboardItem) {
        guard let index = clipboardItems.firstIndex(where: { $0.id == item.id }) else {
            return
        }
        clipboardItems[index].isPinned.toggle()
        persistClipboard()
    }

    func updateClipboardItemTitle(_ item: ClipboardItem, title: String) {
        guard let index = clipboardItems.firstIndex(where: { $0.id == item.id }) else {
            return
        }
        clipboardItems[index].title = SmartTitleService.clippedTitle(title)
        persistClipboard()
        statusMessage = "Title updated"
    }

    func copyAgain(_ item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        switch item.kind {
        case .text, .url:
            if let text = item.text {
                pasteboard.setString(text, forType: .string)
            }
        case .image:
            if let filename = item.imageFilename,
               let image = NSImage(contentsOf: storage.imageURL(for: filename)) {
                pasteboard.writeObjects([image])
            }
        case .files:
            let urls = item.filePaths.map { URL(fileURLWithPath: $0) as NSURL }
            pasteboard.writeObjects(urls)
        }
        clipboardMonitor.ignoreProgrammaticPaste()
        statusMessage = "Copied again"
    }

    func makeSnippet(from item: ClipboardItem) {
        guard let text = item.text, !text.isEmpty else {
            statusMessage = "Only text can become a snippet"
            return
        }
        let trigger = nextAvailableTrigger(from: item.preview)
        let snippet = Snippet(
            title: item.kind == .url ? "Saved link" : "Saved text",
            trigger: trigger,
            body: text
        )
        snippets.insert(snippet, at: 0)
        selectedSnippetID = snippet.id
        persistSnippets()
        statusMessage = "Snippet created"
    }

    func addBlankSnippet() {
        let snippet = Snippet(title: "New snippet", trigger: ";new", body: "")
        snippets.insert(snippet, at: 0)
        selectedSnippetID = snippet.id
        persistSnippets()
    }

    func updateSnippet(_ snippet: Snippet) {
        guard let index = snippets.firstIndex(where: { $0.id == snippet.id }) else {
            return
        }
        var updated = snippet
        updated.updatedAt = Date()
        snippets[index] = updated
        persistSnippets()
    }

    func deleteSnippet(_ snippet: Snippet) {
        snippets.removeAll { $0.id == snippet.id }
        persistSnippets()
        selectedSnippetID = snippets.first?.id
    }

    func moveSnippets(from source: IndexSet, to destination: Int, in visibleSnippets: [Snippet]) {
        let movedIDs = source.map { visibleSnippets[$0].id }
        var reorderedVisibleIDs = visibleSnippets.map(\.id)
        reorderedVisibleIDs.move(fromOffsets: source, toOffset: destination)

        let oldSnippets = snippets
        let visibleIDSet = Set(reorderedVisibleIDs)
        var nextVisibleIndex = 0
        snippets = oldSnippets.map { snippet in
            guard visibleIDSet.contains(snippet.id),
                  let replacementID = reorderedVisibleIDs[safe: nextVisibleIndex],
                  let replacement = oldSnippets.first(where: { $0.id == replacementID })
            else {
                return snippet
            }
            nextVisibleIndex += 1
            return replacement
        }

        selectedSnippetID = movedIDs.first ?? selectedSnippetID
        persistSnippets()
        statusMessage = "Snippet order updated"
    }

    func pasteSnippetBody(_ snippet: Snippet) {
        clipboardMonitor.ignoreProgrammaticPaste()
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(snippet.body, forType: .string)
        statusMessage = "Copied snippet text"
    }

    func exportSnippetsBackup() {
        let panel = NSSavePanel()
        panel.title = "Export Snippets"
        panel.nameFieldStringValue = "ClipShelf Snippets \(Self.backupDateStamp()).json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else {
            return
        }

        let backup = SnippetBackup(exportedAt: Date(), snippets: snippets)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        do {
            let data = try encoder.encode(backup)
            try data.write(to: url, options: [.atomic])
            statusMessage = "Snippets exported"
        } catch {
            statusMessage = "Could not export snippets"
        }
    }

    func importSnippetsBackup() {
        let panel = NSOpenPanel()
        panel.title = "Import Snippets"
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, let url = panel.url else {
            return
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        do {
            let data = try Data(contentsOf: url)
            let importedSnippets: [Snippet]
            if let backup = try? decoder.decode(SnippetBackup.self, from: data) {
                importedSnippets = backup.snippets
            } else {
                importedSnippets = try decoder.decode([Snippet].self, from: data)
            }

            let count = mergeImportedSnippets(importedSnippets)
            persistSnippets()
            statusMessage = "Imported \(count) snippet\(count == 1 ? "" : "s")"
        } catch {
            statusMessage = "Could not import snippets"
        }
    }

    func requestAccessibilityPermission() {
        permissionStatus = TextExpansionService.requestPermissions()
        statusMessage = permissionStatus.summary
        if settings.expansionEnabled {
            textExpansionService.start()
        }
    }

    func refreshPermissionStatus() {
        permissionStatus = TextExpansionService.currentPermissions()
    }

    func imageURL(for item: ClipboardItem) -> URL? {
        guard let filename = item.imageFilename else {
            return nil
        }
        return storage.imageURL(for: filename)
    }

    private func configureServices() {
        clipboardMonitor.settingsProvider = { [weak self] in
            MainActor.assumeIsolated {
                self?.settings ?? AppSettings()
            }
        }
        clipboardMonitor.onItemCaptured = { [weak self] item in
            Task { @MainActor in
                self?.addClipboardItem(item)
            }
        }
        clipboardMonitor.onStatusChanged = { [weak self] message in
            Task { @MainActor in
                self?.statusMessage = message
            }
        }

        textExpansionService.settingsProvider = { [weak self] in
            MainActor.assumeIsolated {
                self?.settings ?? AppSettings()
            }
        }
        textExpansionService.snippetsProvider = { [weak self] in
            MainActor.assumeIsolated {
                self?.snippets ?? []
            }
        }
        textExpansionService.onProgrammaticPaste = { [weak self] in
            Task { @MainActor in
                self?.clipboardMonitor.ignoreProgrammaticPaste(for: 3)
            }
        }
        textExpansionService.onStatusChanged = { [weak self] message in
            Task { @MainActor in
                self?.statusMessage = message
            }
        }
    }

    private func filtered(_ items: [ClipboardItem]) -> [ClipboardItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let ordered = items.filter(\.isPinned) + items.filter { !$0.isPinned }
        guard !query.isEmpty else {
            return ordered
        }
        return ordered.filter {
            $0.title.lowercased().contains(query)
            || $0.preview.lowercased().contains(query)
            || ($0.text ?? "").lowercased().contains(query)
            || $0.filePaths.joined(separator: " ").lowercased().contains(query)
        }
    }

    private func nextAvailableTrigger(from preview: String) -> String {
        let words = preview
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
        let base = words.first.map { ";\($0.prefix(12))" } ?? ";snippet"
        var candidate = base
        var suffix = 2
        while snippets.contains(where: { $0.trigger == candidate }) {
            candidate = "\(base)\(suffix)"
            suffix += 1
        }
        return candidate
    }

    private func pruneExpiredItems() {
        guard settings.retentionDays > 0 else {
            return
        }
        let cutoff = Calendar.current.date(byAdding: .day, value: -settings.retentionDays, to: Date()) ?? .distantPast
        clipboardItems.removeAll { !$0.isPinned && $0.copiedAt < cutoff }
    }

    private func persistClipboard() {
        storage.saveClipboardItems(clipboardItems)
    }

    private func persistSnippets() {
        storage.saveSnippets(snippets)
    }

    private func mergeImportedSnippets(_ imported: [Snippet]) -> Int {
        var added = 0
        for snippet in imported where !snippet.trigger.isEmpty || !snippet.body.isEmpty {
            if let existingIndex = snippets.firstIndex(where: { $0.id == snippet.id }) {
                snippets[existingIndex] = snippet
                added += 1
            } else {
                var importedSnippet = snippet
                if !importedSnippet.trigger.isEmpty,
                   snippets.contains(where: { $0.trigger == importedSnippet.trigger }) {
                    importedSnippet.trigger = nextAvailableImportedTrigger(importedSnippet.trigger)
                    importedSnippet.title = "\(importedSnippet.title) copy"
                }
                snippets.insert(importedSnippet, at: 0)
                added += 1
            }
        }
        return added
    }

    private func nextAvailableImportedTrigger(_ trigger: String) -> String {
        var suffix = 2
        var candidate = "\(trigger)\(suffix)"
        while snippets.contains(where: { $0.trigger == candidate }) {
            suffix += 1
            candidate = "\(trigger)\(suffix)"
        }
        return candidate
    }

    private static func backupDateStamp() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH-mm"
        return formatter.string(from: Date())
    }
}

struct SnippetBackup: Codable {
    var exportedAt: Date
    var snippets: [Snippet]
}
