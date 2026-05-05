import SwiftUI

struct HelpView: View {
    @EnvironmentObject private var store: ClipShelfStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Get Started")
                        .font(.largeTitle.bold())
                    Text("ClipShelf saves what you copy and lets you expand long reusable text with short typed shortcuts.")
                        .foregroundStyle(.secondary)
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 14)], spacing: 14) {
                    HelpCard(
                        icon: "list.clipboard",
                        title: "Clipboard History",
                        text: "Copy text, links, files, or images. ClipShelf keeps a searchable local history while capture is on."
                    )
                    HelpCard(
                        icon: "text.badge.plus",
                        title: "Snippets",
                        text: "Save long reusable text with a shortcut such as ;batch. Type the shortcut in another app to expand it."
                    )
                    HelpCard(
                        icon: "pin",
                        title: "Pinned Items",
                        text: "Pin clipboard items you want to find again. Pinning does not create a typed shortcut."
                    )
                    HelpCard(
                        icon: "lock.shield",
                        title: "Privacy",
                        text: "Everything stays local. Pause capture any time, exclude private apps, and skip likely secrets."
                    )
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Setup Checklist")
                        .font(.title2.bold())

                    ChecklistRow(
                        isDone: store.settings.captureEnabled,
                        title: "Capture is on",
                        detail: "New copied items are saved to Clipboard."
                    )
                    ChecklistRow(
                        isDone: store.permissionStatus.canWatchTyping,
                        title: "Input Monitoring allowed",
                        detail: "Required for ClipShelf to see typed shortcuts."
                    )
                    ChecklistRow(
                        isDone: store.permissionStatus.canPasteIntoApps,
                        title: "Accessibility allowed",
                        detail: "Required for ClipShelf to replace the shortcut with saved text."
                    )
                    ChecklistRow(
                        isDone: !store.snippets.isEmpty,
                        title: "At least one snippet saved",
                        detail: "Create a snippet from copied text or from the Snippets section."
                    )
                }
                .padding(18)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 10) {
                    Text("Useful Shortcuts")
                        .font(.title2.bold())
                    Text("Command A selects visible clipboard items in the clipboard list. Shift click selects a range. Command click toggles individual items. Drag clipboard items or snippets to reorder them. Press Delete when selected items are ready to remove.")
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: 980, alignment: .leading)
            .padding(28)
        }
        .onAppear {
            store.refreshPermissionStatus()
        }
    }
}

struct HelpCard: View {
    let icon: String
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.secondary)
            Text(title)
                .font(.headline)
            Text(text)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
}

struct ChecklistRow: View {
    let isDone: Bool
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isDone ? .green : .secondary)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
