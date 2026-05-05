import SwiftUI

struct ClipboardView: View {
    @EnvironmentObject private var store: ClipShelfStore
    let items: [ClipboardItem]
    let title: String

    var body: some View {
        NavigationSplitView {
            List(selection: $store.selectedItemID) {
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
                ToolbarItem {
                    Button(role: .destructive) {
                        store.clearClipboardHistory()
                    } label: {
                        Label("Clear All", systemImage: "trash")
                    }
                    .disabled(store.clipboardItems.isEmpty)
                }
            }
        } detail: {
            ClipboardDetailView(item: store.selectedItem)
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
                    Text(item.preview.isEmpty ? item.title : item.preview)
                        .lineLimit(1)
                    Spacer()
                    Text(Formatters.relativeDate.localizedString(for: item.copiedAt, relativeTo: Date()))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(item.kind.label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ClipboardDetailView: View {
    @EnvironmentObject private var store: ClipShelfStore
    let item: ClipboardItem?

    var body: some View {
        Group {
            if let item {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Label(item.kind.label, systemImage: item.kind.systemImage)
                                .font(.headline)
                            Spacer()
                            Text(Formatters.itemDate.string(from: item.copiedAt))
                                .foregroundStyle(.secondary)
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
    }
}
