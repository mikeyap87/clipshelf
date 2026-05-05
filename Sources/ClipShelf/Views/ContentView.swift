import SwiftUI

enum ClipShelfSection: String, CaseIterable, Identifiable {
    case clipboard = "Clipboard"
    case snippets = "Snippets"
    case pinned = "Pinned"
    case settings = "Settings"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .clipboard: "list.clipboard"
        case .snippets: "text.badge.plus"
        case .pinned: "pin"
        case .settings: "gearshape"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var store: ClipShelfStore
    @State private var selection: ClipShelfSection? = .clipboard

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                ForEach(ClipShelfSection.allCases) { section in
                    Label(section.rawValue, systemImage: section.systemImage)
                        .tag(section)
                }
            }
            .listStyle(.sidebar)
            .navigationTitle("ClipShelf")
        } detail: {
            Group {
                switch selection ?? .clipboard {
                case .clipboard:
                    ClipboardView(items: store.filteredClipboardItems, title: "Clipboard")
                case .snippets:
                    SnippetsView()
                case .pinned:
                    ClipboardView(items: store.pinnedClipboardItems, title: "Pinned")
                case .settings:
                    SettingsView()
                }
            }
            .toolbar {
                ToolbarItemGroup {
                    CaptureStatePill()
                    Button {
                        store.addBlankSnippet()
                        selection = .snippets
                    } label: {
                        Label("New Snippet", systemImage: "plus")
                    }
                }
            }
        }
        .searchable(text: $store.searchText, placement: .toolbar, prompt: "Search clipboard and snippets")
        .safeAreaInset(edge: .bottom) {
            StatusBar()
        }
    }
}

struct CaptureStatePill: View {
    @EnvironmentObject private var store: ClipShelfStore

    var body: some View {
        Button {
            store.toggleCapture()
        } label: {
            Label(
                store.settings.captureEnabled ? "Capture On" : "Paused",
                systemImage: store.settings.captureEnabled ? "record.circle" : "pause.circle"
            )
        }
        .help(store.settings.captureEnabled ? "Pause clipboard capture" : "Resume clipboard capture")
    }
}

struct StatusBar: View {
    @EnvironmentObject private var store: ClipShelfStore

    var body: some View {
        HStack {
            Text(store.statusMessage)
                .foregroundStyle(.secondary)
            Spacer()
            Text("\(store.clipboardItems.count) history items")
                .foregroundStyle(.secondary)
            Text("\(store.snippets.count) snippets")
                .foregroundStyle(.secondary)
        }
        .font(.caption)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.bar)
    }
}
