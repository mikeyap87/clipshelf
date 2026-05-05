import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: ClipShelfStore
    @State private var excludedAppsText = ""

    var body: some View {
        Form {
            Section("Capture") {
                Toggle("Save clipboard history", isOn: captureBinding)
                Toggle("Skip likely passwords, tokens, and keys", isOn: sensitiveBinding)
                Stepper("Keep history for \(store.settings.retentionDays) days", value: retentionBinding, in: 1...365)
            }

            Section("Automatic Text Replacement") {
                Toggle("Replace typed shortcuts automatically", isOn: expansionBinding)
                LabeledContent("Permission Status") {
                    Text(store.permissionStatus.summary)
                        .foregroundStyle(store.permissionStatus.canWatchTyping && store.permissionStatus.canPasteIntoApps ? .green : .orange)
                }
                Text(store.permissionStatus.detail)
                    .foregroundStyle(.secondary)

                Button("Request Text Replacement Permissions") {
                    store.requestAccessibilityPermission()
                }
                Button("Refresh Permission Status") {
                    store.refreshPermissionStatus()
                }
                Text("ClipShelf needs Input Monitoring to see typed shortcuts like ;batch, and Accessibility to delete the typed shortcut and paste the saved text.")
                    .foregroundStyle(.secondary)
            }

            Section("Private Apps") {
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

            Section("Snippet Backups") {
                Button("Export Snippets") {
                    store.exportSnippetsBackup()
                }
                Button("Import Snippets") {
                    store.importSnippetsBackup()
                }
                Text("Exports and imports local JSON backups of your snippets. Clipboard history stays separate.")
                    .foregroundStyle(.secondary)
            }

            Section("Local Storage") {
                Text(store.storage.baseURL.path)
                    .textSelection(.enabled)
                    .font(.body.monospaced())
                Button("Clear Clipboard History", role: .destructive) {
                    store.clearClipboardHistory()
                }
            }
        }
        .formStyle(.grouped)
        .padding()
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
