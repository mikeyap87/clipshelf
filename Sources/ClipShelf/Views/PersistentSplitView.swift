import SwiftUI

struct PersistentSplitView<Sidebar: View, Detail: View>: View {
    private let storageKey: String
    private let defaultLeftWidth: Double
    private let minLeftWidth: CGFloat
    private let minRightWidth: CGFloat
    private let sidebar: Sidebar
    private let detail: Detail

    @AppStorage private var leftWidth: Double

    init(
        storageKey: String,
        defaultLeftWidth: Double = 380,
        minLeftWidth: CGFloat = 280,
        minRightWidth: CGFloat = 520,
        @ViewBuilder sidebar: () -> Sidebar,
        @ViewBuilder detail: () -> Detail
    ) {
        self.storageKey = storageKey
        self.defaultLeftWidth = defaultLeftWidth
        self.minLeftWidth = minLeftWidth
        self.minRightWidth = minRightWidth
        self.sidebar = sidebar()
        self.detail = detail()
        _leftWidth = AppStorage(wrappedValue: defaultLeftWidth, storageKey)
    }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let clampedLeftWidth = clamped(leftWidth, totalWidth: width)

            HStack(spacing: 0) {
                sidebar
                    .frame(width: clampedLeftWidth)

                SplitHandle()
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                leftWidth = Double(clamped(clampedLeftWidth + value.translation.width, totalWidth: width))
                            }
                    )

                detail
                    .frame(width: max(minRightWidth, width - clampedLeftWidth - 7))
            }
            .onAppear {
                leftWidth = Double(clamped(leftWidth, totalWidth: width))
            }
        }
    }

    private func clamped(_ value: Double, totalWidth: CGFloat) -> CGFloat {
        clamped(CGFloat(value), totalWidth: totalWidth)
    }

    private func clamped(_ value: CGFloat, totalWidth: CGFloat) -> CGFloat {
        let maxLeft = max(minLeftWidth, totalWidth - minRightWidth - 7)
        return min(max(value, minLeftWidth), maxLeft)
    }
}

struct SplitHandle: View {
    @State private var isHovering = false

    var body: some View {
        Rectangle()
            .fill(isHovering ? Color.accentColor.opacity(0.55) : Color.secondary.opacity(0.28))
            .frame(width: isHovering ? 7 : 5)
            .contentShape(Rectangle())
            .onHover { hovering in
                isHovering = hovering
                if hovering {
                    NSCursor.resizeLeftRight.push()
                } else {
                    NSCursor.pop()
                }
            }
            .accessibilityLabel("Resize split view")
    }
}
