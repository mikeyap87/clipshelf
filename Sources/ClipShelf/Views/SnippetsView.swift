import SwiftUI

struct SnippetsView: View {
    @EnvironmentObject private var store: ClipShelfStore

    var body: some View {
        NavigationSplitView {
            List(selection: $store.selectedSnippetID) {
                ForEach(store.filteredSnippets) { snippet in
                    SnippetRow(snippet: snippet)
                        .tag(snippet.id)
                        .contextMenu {
                            Button("Copy Body") {
                                store.pasteSnippetBody(snippet)
                            }
                            Button("Delete", role: .destructive) {
                                store.deleteSnippet(snippet)
                            }
                        }
                }
            }
            .navigationTitle("Snippets")
            .toolbar {
                ToolbarItemGroup {
                    Button {
                        store.addBlankSnippet()
                    } label: {
                        Label("New Snippet", systemImage: "plus")
                    }

                    if let snippet = store.selectedSnippet {
                        Button(role: .destructive) {
                            store.deleteSnippet(snippet)
                        } label: {
                            Label("Delete Snippet", systemImage: "trash")
                        }
                    }
                }
            }
        } detail: {
            if let snippet = store.selectedSnippet {
                SnippetEditorView(snippet: snippet)
                    .id(snippet.id)
            } else {
                ContentUnavailableView("No Snippet Selected", systemImage: "text.badge.plus")
            }
        }
    }
}

struct SnippetRow: View {
    let snippet: Snippet

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: snippet.isEnabled ? "text.cursor" : "pause.circle")
                .foregroundStyle(snippet.isEnabled ? Color.secondary : Color.orange)
                .frame(width: 18)

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(snippet.title)
                        .lineLimit(1)
                    Spacer()
                    Text(snippet.trigger)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text(snippet.body.trimmedForPreview)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
    }
}

struct SnippetEditorView: View {
    @EnvironmentObject private var store: ClipShelfStore
    @State private var draft: Snippet

    init(snippet: Snippet) {
        _draft = State(initialValue: snippet)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Snippet")
                    .font(.title2.bold())
                Spacer()
                Toggle("Enabled", isOn: $draft.isEnabled)
                    .toggleStyle(.switch)
                Button("Save") {
                    store.updateSnippet(draft)
                }
                .keyboardShortcut("s", modifiers: [.command])
                Button("Delete", role: .destructive) {
                    store.deleteSnippet(draft)
                }
            }

            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 12) {
                GridRow {
                    Text("Title")
                        .foregroundStyle(.secondary)
                    TextField("Proposal reply", text: $draft.title)
                }
                GridRow {
                    Text("Shortcut")
                        .foregroundStyle(.secondary)
                    TextField(";proposal", text: $draft.trigger)
                        .font(.body.monospaced())
                }
                GridRow {
                    Text("Tags")
                        .foregroundStyle(.secondary)
                    TextField("sales, email, application", text: tagsBinding)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Replacement Text")
                    .foregroundStyle(.secondary)
                TextEditor(text: $draft.body)
                    .font(.body.monospaced())
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                    .frame(minHeight: 260)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Notes")
                    .foregroundStyle(.secondary)
                TextField("Optional note", text: $draft.notes, axis: .vertical)
            }

            Text("Type \(draft.trigger.isEmpty ? "your shortcut" : draft.trigger) in another app to test automatic replacement after permissions are granted.")
                .font(.callout)
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding()
    }

    private var tagsBinding: Binding<String> {
        Binding {
            draft.tags.joined(separator: ", ")
        } set: { value in
            draft.tags = value
                .split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        }
    }
}
