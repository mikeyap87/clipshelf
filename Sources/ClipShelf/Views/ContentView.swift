import SwiftUI

enum ClipShelfSection: String, CaseIterable, Identifiable {
    case clipboard = "Clipboard"
    case snippets = "Snippets"
    case pinned = "Pinned Items"
    case settings = "Settings"
    case help = "Help"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .clipboard: "list.clipboard"
        case .snippets: "text.badge.plus"
        case .pinned: "pin"
        case .settings: "gearshape"
        case .help: "questionmark.circle"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var store: ClipShelfStore
    @State private var selection: ClipShelfSection = .clipboard

    var body: some View {
        HStack(spacing: 0) {
            AppSidebar(selection: $selection)

            Divider()

            Group {
                selectedView
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .searchable(text: $store.searchText, placement: .toolbar, prompt: "Search clipboard and snippets")
        .safeAreaInset(edge: .bottom) {
            StatusBar()
        }
    }

    @ViewBuilder
    private var selectedView: some View {
        switch selection {
        case .clipboard:
            ClipboardView(items: store.filteredClipboardItems, title: "Clipboard")
        case .snippets:
            SnippetsView()
        case .pinned:
            ClipboardView(items: store.pinnedClipboardItems, title: "Pinned Items")
        case .settings:
            SettingsView()
        case .help:
            HelpView()
        }
    }
}

struct AppSidebar: View {
    @Binding var selection: ClipShelfSection

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 10) {
                BrandMarkView(size: 32)
                Text("ClipShelf")
                    .font(.headline)
            }
            .padding(.horizontal, 16)
            .padding(.top, 54)

            VStack(spacing: 4) {
                ForEach(ClipShelfSection.allCases) { section in
                    SidebarButton(section: section, isSelected: selection == section) {
                        selection = section
                    }
                }
            }
            .padding(.horizontal, 12)

            Spacer()
        }
        .frame(width: 250)
        .background(.bar)
    }
}

struct SidebarButton: View {
    let section: ClipShelfSection
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(section.rawValue, systemImage: section.systemImage)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(isSelected ? Color.white : Color.primary)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isSelected ? Color.accentColor : Color.clear)
        )
    }
}

struct StatusBar: View {
    @EnvironmentObject private var store: ClipShelfStore

    var body: some View {
        HStack {
            Button {
                store.toggleCapture()
            } label: {
                Label(
                    store.settings.captureEnabled ? "Capture On" : "Capture Paused",
                    systemImage: store.settings.captureEnabled ? "record.circle" : "pause.circle"
                )
            }
            .buttonStyle(.plain)
            .foregroundStyle(store.settings.captureEnabled ? .green : .orange)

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
