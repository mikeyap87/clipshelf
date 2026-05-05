import SwiftUI

struct SnippetsView: View {
    @EnvironmentObject private var store: ClipShelfStore

    var body: some View {
        PersistentSplitView(
            storageKey: "snippets.split.leftWidth",
            defaultLeftWidth: 340,
            minLeftWidth: 260,
            minRightWidth: 560
        ) {
            VStack(spacing: 0) {
                SnippetListHeader()
                Divider()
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
                    .onMove { source, destination in
                        store.moveSnippets(from: source, to: destination, in: store.filteredSnippets)
                    }
                }
                .listStyle(.sidebar)
            }
        } detail: {
            if let snippet = store.selectedSnippet {
                SnippetEditorView(snippet: snippet)
                    .id(snippet.id)
            } else {
                SnippetEmptyDetail()
            }
        }
    }
}

struct SnippetListHeader: View {
    @EnvironmentObject private var store: ClipShelfStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Snippets")
                        .font(.headline)
                    Text(store.snippets.isEmpty ? "Create reusable shortcuts for long text." : "\(store.snippets.count) snippet\(store.snippets.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("Drag to reorder")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button {
                    store.addBlankSnippet()
                } label: {
                    Label("New Snippet", systemImage: "plus")
                }
                .controlSize(.small)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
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
                    Text(snippet.trigger.isEmpty ? "No shortcut" : snippet.trigger)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text(snippet.body.isEmpty ? "Add replacement text" : snippet.body.trimmedForPreview)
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
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Snippet")
                            .font(.title2.bold())
                        Text("Type the shortcut in another app to expand the saved text.")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Toggle("Enabled", isOn: $draft.isEnabled)
                        .toggleStyle(.switch)
                }

                VStack(alignment: .leading, spacing: 12) {
                    LabeledContent("Title") {
                        TextField("Proposal reply", text: $draft.title)
                    }
                    LabeledContent("Shortcut") {
                        TextField(";proposal", text: $draft.trigger)
                            .font(.body.monospaced())
                    }
                    LabeledContent("Tags") {
                        TextField("sales, email, application", text: tagsBinding)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Replacement Text")
                        .foregroundStyle(.secondary)
                    TextEditor(text: $draft.body)
                        .font(.body.monospaced())
                        .scrollContentBackground(.hidden)
                        .padding(10)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                        .frame(minHeight: 300)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes")
                        .foregroundStyle(.secondary)
                    TextField("Optional note", text: $draft.notes, axis: .vertical)
                }

                HStack {
                    Button {
                        store.updateSnippet(draft)
                    } label: {
                        Label("Save Changes", systemImage: "checkmark.circle")
                    }
                    .keyboardShortcut("s", modifiers: [.command])

                    Button {
                        store.pasteSnippetBody(draft)
                    } label: {
                        Label("Copy Text", systemImage: "doc.on.doc")
                    }
                    .disabled(draft.body.isEmpty)

                    Spacer()

                    Button(role: .destructive) {
                        store.deleteSnippet(draft)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .buttonStyle(.bordered)
            }
            .frame(maxWidth: 880, alignment: .leading)
            .padding(.horizontal, 28)
            .padding(.vertical, 24)
        }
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

struct SnippetEmptyDetail: View {
    @EnvironmentObject private var store: ClipShelfStore

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "text.badge.plus")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("Create a Snippet")
                .font(.title2.bold())
            Text("Save long text behind a shortcut like ;batch or ;reply.")
                .foregroundStyle(.secondary)
            Button {
                store.addBlankSnippet()
            } label: {
                Label("New Snippet", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
