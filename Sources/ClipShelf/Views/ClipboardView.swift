import SwiftUI

struct ClipboardView: View {
    @EnvironmentObject private var store: ClipShelfStore
    let items: [ClipboardItem]
    let title: String

    var body: some View {
        PersistentSplitView(
            storageKey: title == "Pinned Items" ? "pinned.split.leftWidth" : "clipboard.split.leftWidth",
            defaultLeftWidth: title == "Pinned Items" ? 360 : 410,
            minLeftWidth: 280,
            minRightWidth: 520
        ) {
            VStack(spacing: 0) {
                ClipboardListHeader(items: items, title: title)

                Divider()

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
                    .onMove { source, destination in
                        store.moveClipboardItems(from: source, to: destination, in: items)
                    }
                }
                .listStyle(.sidebar)
            }
        } detail: {
            ClipboardDetailView(item: store.selectedItem, selectedCount: store.selectedItemIDs.count)
        }
    }
}

struct ClipboardListHeader: View {
    @EnvironmentObject private var store: ClipShelfStore
    let items: [ClipboardItem]
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                    Text(summaryText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Menu {
                    Button("Select All") {
                        store.selectAllClipboardItems(in: items)
                    }
                    .disabled(items.isEmpty)

                    Text("Drag items to reorder them")

                    Button("Clear Selection") {
                        store.clearClipboardSelection()
                    }
                    .disabled(store.selectedItemIDs.isEmpty)

                    if title == "Clipboard" {
                        Divider()
                        Button("Clear Entire History", role: .destructive) {
                            store.clearClipboardHistory()
                        }
                        .disabled(store.clipboardItems.isEmpty)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .menuStyle(.button)
                .help("More clipboard actions")
            }

            if !store.selectedItemIDs.isEmpty {
                HStack(spacing: 8) {
                    Text("\(store.selectedItemIDs.count) selected")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Button("Clear") {
                        store.clearClipboardSelection()
                    }
                    .controlSize(.small)

                    Button(role: .destructive) {
                        store.deleteSelectedClipboardItems()
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                    .controlSize(.small)
                    .keyboardShortcut(.delete, modifiers: [])
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var summaryText: String {
        if items.isEmpty {
            return title == "Clipboard" ? "Copy text, links, files, or images to save them here." : "Pinned clipboard favorites appear here."
        }
        return "\(items.count) item\(items.count == 1 ? "" : "s")"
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
                MultiSelectionDetail(selectedCount: selectedCount)
            } else if let item {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        ClipboardItemHeader(item: item, draftTitle: titleBinding(for: item))
                        ClipboardActions(item: item)
                        Divider()
                        ClipboardPreview(item: item)
                    }
                    .frame(maxWidth: 880, alignment: .leading)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 24)
                }
            } else {
                ClipboardEmptyDetail()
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

struct ClipboardItemHeader: View {
    let item: ClipboardItem
    @Binding var draftTitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(item.kind.label, systemImage: item.kind.systemImage)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(Formatters.itemDate.string(from: item.copiedAt))
                    .foregroundStyle(.secondary)
            }

            TextField("Item title", text: $draftTitle)
                .font(.title2.weight(.semibold))
                .textFieldStyle(.plain)
                .padding(.vertical, 6)

            if !item.preview.isEmpty {
                Text(item.preview)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct ClipboardActions: View {
    @EnvironmentObject private var store: ClipShelfStore
    let item: ClipboardItem

    var body: some View {
        HStack(spacing: 10) {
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
            .help(item.text == nil ? "Only text clipboard items can become snippets." : "Turn this copied text into a reusable shortcut.")

            Button {
                store.togglePin(item)
            } label: {
                Label(item.isPinned ? "Unpin" : "Pin", systemImage: item.isPinned ? "pin.slash" : "pin")
            }
            .help("Keep this clipboard item easy to find.")

            Spacer()

            Button(role: .destructive) {
                store.deleteClipboardItem(item)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .buttonStyle(.bordered)
    }
}

struct ClipboardPreview: View {
    @EnvironmentObject private var store: ClipShelfStore
    let item: ClipboardItem

    var body: some View {
        Group {
            if let text = item.text {
                Text(text)
                    .textSelection(.enabled)
                    .font(.body.monospaced())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(18)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            } else if let imageURL = store.imageURL(for: item),
                      let nsImage = NSImage(contentsOf: imageURL) {
                Image(nsImage: nsImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            } else if !item.filePaths.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(item.filePaths, id: \.self) { path in
                        Text(path)
                            .textSelection(.enabled)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            } else {
                ContentUnavailableView("No Preview", systemImage: "eye.slash")
            }
        }
    }
}

struct MultiSelectionDetail: View {
    @EnvironmentObject private var store: ClipShelfStore
    let selectedCount: Int

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "checklist")
                .font(.system(size: 42))
                .foregroundStyle(.secondary)
            Text("\(selectedCount) Items Selected")
                .font(.title2.bold())
            Text("Delete them together, or clear the selection to inspect one item.")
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
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct ClipboardEmptyDetail: View {
    var body: some View {
        ContentUnavailableView {
            Label("Copy Something", systemImage: "list.clipboard")
        } description: {
            Text("ClipShelf will save copied text, links, images, and files while capture is on.")
        }
    }
}
