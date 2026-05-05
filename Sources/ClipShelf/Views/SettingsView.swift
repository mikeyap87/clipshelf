import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: ClipShelfStore
    @State private var excludedAppsText = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Settings")
                        .font(.largeTitle.bold())
                    Text("Control capture, text replacement permissions, privacy, and backups.")
                        .foregroundStyle(.secondary)
                }

                SettingsPanel("Capture") {
                    Toggle("Save clipboard history", isOn: captureBinding)
                    Toggle("Skip likely passwords, tokens, and keys", isOn: sensitiveBinding)
                    Stepper("Keep history for \(store.settings.retentionDays) days", value: retentionBinding, in: 1...365)
                }

                SettingsPanel("Automatic Text Replacement") {
                    Toggle("Replace typed shortcuts automatically", isOn: expansionBinding)
                    LabeledContent("Permission Status") {
                        Text(store.permissionStatus.summary)
                            .foregroundStyle(store.permissionStatus.canWatchTyping && store.permissionStatus.canPasteIntoApps ? .green : .orange)
                    }
                    Text(store.permissionStatus.detail)
                        .foregroundStyle(.secondary)

                    HStack {
                        Button("Request Permissions") {
                            store.requestAccessibilityPermission()
                        }
                        Button("Refresh Status") {
                            store.refreshPermissionStatus()
                        }
                    }
                    Text("Input Monitoring lets ClipShelf see shortcuts like ;batch. Accessibility lets it replace that shortcut with saved text.")
                        .foregroundStyle(.secondary)
                }

                SettingsPanel("Private Apps") {
                    TextField("One app name per line", text: $excludedAppsText, axis: .vertical)
                        .font(.body.monospaced())
                        .lineLimit(6...10)
                        .onAppear {
                            excludedAppsText = store.settings.excludedApps.joined(separator: "\n")
                        }
                        .onChange(of: excludedAppsText) { _, newValue in
                            store.settings.excludedApps = newValue
                                .split(separator: "\n")
                                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                                .filter { !$0.isEmpty }
                            store.saveSettings()
                        }
                    Text("ClipShelf will not save clipboard content or expand shortcuts while one of these apps is active.")
                        .foregroundStyle(.secondary)
                }

                SettingsPanel("Snippet Backups") {
                    HStack {
                        Button("Export Snippets") {
                            store.exportSnippetsBackup()
                        }
                        Button("Import Snippets") {
                            store.importSnippetsBackup()
                        }
                    }
                    Text("Exports and imports local JSON backups of your snippets. Clipboard history stays separate.")
                        .foregroundStyle(.secondary)
                }

                SettingsPanel("Local Storage") {
                    Text(store.storage.baseURL.path)
                        .textSelection(.enabled)
                        .font(.body.monospaced())
                    Button("Clear Clipboard History", role: .destructive) {
                        store.clearClipboardHistory()
                    }
                }
            }
            .frame(maxWidth: 900, alignment: .leading)
            .padding(28)
        }
        .navigationTitle("Settings")
    }

    private var captureBinding: Binding<Bool> {
        Binding {
            store.settings.captureEnabled
        } set: { value in
            store.settings.captureEnabled = value
            store.saveSettings()
        }
    }

    private var sensitiveBinding: Binding<Bool> {
        Binding {
            store.settings.skipLikelySecrets
        } set: { value in
            store.settings.skipLikelySecrets = value
            store.saveSettings()
        }
    }

    private var expansionBinding: Binding<Bool> {
        Binding {
            store.settings.expansionEnabled
        } set: { _ in
            store.toggleExpansion()
        }
    }

    private var retentionBinding: Binding<Int> {
        Binding {
            store.settings.retentionDays
        } set: { value in
            store.settings.retentionDays = value
            store.saveSettings()
        }
    }
}

struct SettingsPanel<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3.bold())
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
}
