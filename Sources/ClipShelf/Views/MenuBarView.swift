import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject private var store: ClipShelfStore
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                BrandMarkView(size: 28)
                Text("ClipShelf")
                    .font(.headline)
            }

            Button("Open ClipShelf") {
                openWindow(id: "main")
            }

            Divider()

            Button(store.settings.captureEnabled ? "Pause Capture" : "Resume Capture") {
                store.toggleCapture()
            }

            Button(store.settings.expansionEnabled ? "Turn Off Text Replacement" : "Turn On Text Replacement") {
                store.toggleExpansion()
            }

            Divider()

            if store.clipboardItems.isEmpty {
                Text("No clipboard history yet")
                    .foregroundStyle(.secondary)
            } else {
                Text("Recent")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ForEach(store.clipboardItems.prefix(5)) { item in
                    Button {
                        store.copyAgain(item)
                    } label: {
                        Label(item.preview, systemImage: item.kind.systemImage)
                            .lineLimit(1)
                    }
                }
            }

            Divider()

            if store.snippets.isEmpty {
                Text("No snippets yet")
                    .foregroundStyle(.secondary)
            } else {
                Text("Snippets")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ForEach(store.snippets.prefix(5)) { snippet in
                    Button {
                        store.pasteSnippetBody(snippet)
                    } label: {
                        Label(snippet.trigger, systemImage: "text.cursor")
                    }
                }
            }

            Divider()

            Button("Quit ClipShelf") {
                NSApp.terminate(nil)
            }
        }
        .frame(width: 280)
    }
}
