import SwiftUI

struct ClipboardView: View {
    @EnvironmentObject private var store: ClipShelfStore
    let items: [ClipboardItem]
    let title: String

    var body: some View {
        NavigationSplitView {
            List(selection: $store.selectedItemIDs) {
                if title == "Pinned Items" {
                    Text("Pinned items are clipboard favorites. They stay easy to find, but they do not auto-expand like snippets.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 6)
                }

                ForEach(items) { item in
                    ClipboardRow(item: item)
                        .tag(item.id)
                        .contextMenu {
                            Button("Copy Again") {
                                store.copyAgain(item)
                            }
                            Button("Save as Snippet") {
                                store.makeSnippet(from: item)
                            }
                            .disabled(item.text == nil)
                            Button(item.isPinned ? "Unpin" : "Pin") {
                                store.togglePin(item)
                            }
                            Divider()
                            Button("Delete", role: .destructive) {
                                store.deleteClipboardItem(item)
                            }
                        }
                }
                .onDelete { offsets in
                    store.deleteClipboardItems(at: offsets, in: items)
                }
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItemGroup {
                    Button {
                        store.selectAllClipboardItems(in: items)
                    } label: {
                        Label("Select All", systemImage: "checklist")
                    }
                    .keyboardShortcut("a", modifiers: [.command])
                    .disabled(items.isEmpty)

                    Button {
                        store.clearClipboardSelection()
                    } label: {
                        Label("Clear Selection", systemImage: "xmark.circle")
                    }
                    .disabled(store.selectedItemIDs.isEmpty)

                    if !store.selectedItemIDs.isEmpty {
                        Button(role: .destructive) {
                            store.deleteSelectedClipboardItems()
                        } label: {
                            Label("Delete \(store.selectedItemIDs.count)", systemImage: "trash")
                        }
                        .keyboardShortcut(.delete, modifiers: [])
                    }

                    if title == "Clipboard" {
                        Menu {
                            Button(role: .destructive) {
                                store.clearClipboardHistory()
                            } label: {
                                Label("Clear Entire History", systemImage: "trash.slash")
                            }
                            .disabled(store.clipboardItems.isEmpty)
                        } label: {
                            Label("More", systemImage: "ellipsis.circle")
                        }
                    }
                }
            }
        } detail: {
            ClipboardDetailView(item: store.selectedItem, selectedCount: store.selectedItemIDs.count)
        }
    }
}

struct ClipboardRow: View {
    let item: ClipboardItem

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: item.isPinned ? "pin.fill" : item.kind.systemImage)
                .foregroundStyle(item.isPinned ? .yellow : .secondary)
                .frame(width: 18)

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(item.title)
                        .lineLimit(1)
                    Spacer()
                    Text(Formatters.relativeDate.localizedString(for: item.copiedAt, relativeTo: Date()))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(item.preview.isEmpty ? item.kind.label : item.preview)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ClipboardDetailView: View {
    @EnvironmentObject private var store: ClipShelfStore
    let item: ClipboardItem?
    let selectedCount: Int
    @State private var draftTitle = ""

    var body: some View {
        Group {
            if selectedCount > 1 {
                VStack(spacing: 16) {
                    Image(systemName: "checklist")
                        .font(.system(size: 42))
                        .foregroundStyle(.secondary)
                    Text("\(selectedCount) Items Selected")
                        .font(.title2.bold())
                    Text("Use Delete Selected to remove them, or Clear Selection to start over.")
                        .foregroundStyle(.secondary)
                    HStack {
                        Button(role: .destructive) {
                            store.deleteSelectedClipboardItems()
                        } label: {
                            Label("Delete Selected", systemImage: "trash")
                        }
                        Button {
                            store.clearClipboardSelection()
                        } label: {
                            Label("Clear Selection", systemImage: "xmark.circle")
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else if let item {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label(item.kind.label, systemImage: item.kind.systemImage)
                                    .font(.headline)
                                Spacer()
                                Text(Formatters.itemDate.string(from: item.copiedAt))
                                    .foregroundStyle(.secondary)
                            }

                            TextField("Item title", text: titleBinding(for: item))
                                .font(.title2.bold())
                                .textFieldStyle(.roundedBorder)

                            Text(item.preview)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }

                        HStack {
                            Button {
                                store.copyAgain(item)
                            } label: {
                                Label("Copy Again", systemImage: "doc.on.doc")
                            }

                            Button {
                                store.makeSnippet(from: item)
                            } label: {
                                Label("Save as Snippet", systemImage: "text.badge.plus")
                            }
                            .disabled(item.text == nil)

                            Button {
                                store.togglePin(item)
                            } label: {
                                Label(item.isPinned ? "Unpin" : "Pin", systemImage: item.isPinned ? "pin.slash" : "pin")
                            }

                            Button(role: .destructive) {
                                store.deleteClipboardItem(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }

                        Divider()

                        if let text = item.text {
                            Text(text)
                                .textSelection(.enabled)
                                .font(.body.monospaced())
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                        } else if let imageURL = store.imageURL(for: item),
                                  let nsImage = NSImage(contentsOf: imageURL) {
                            Image(nsImage: nsImage)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                        } else if !item.filePaths.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(item.filePaths, id: \.self) { path in
                                    Text(path)
                                        .textSelection(.enabled)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                        } else {
                            ContentUnavailableView("No Preview", systemImage: "eye.slash")
                        }
                    }
                    .padding()
                }
            } else {
                ContentUnavailableView("No Clipboard Item Selected", systemImage: "list.clipboard")
            }
        }
        .onAppear {
            draftTitle = item?.title ?? ""
        }
        .onChange(of: item?.id) { _, _ in
            draftTitle = item?.title ?? ""
        }
    }

    private func titleBinding(for item: ClipboardItem) -> Binding<String> {
        Binding {
            draftTitle.isEmpty ? item.title : draftTitle
        } set: { newValue in
            draftTitle = newValue
            store.updateClipboardItemTitle(item, title: newValue)
        }
    }
}
