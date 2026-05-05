import SwiftUI

struct BrandMarkView: View {
    var size: CGFloat = 34

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.24)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.14, green: 0.45, blue: 0.78),
                            Color(red: 0.17, green: 0.70, blue: 0.56)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            RoundedRectangle(cornerRadius: size * 0.12)
                .stroke(.white.opacity(0.88), lineWidth: max(2, size * 0.07))
                .frame(width: size * 0.56, height: size * 0.66)
                .offset(x: -size * 0.04, y: size * 0.04)

            Image(systemName: "text.cursor")
                .font(.system(size: size * 0.32, weight: .semibold))
                .foregroundStyle(.white)
                .offset(x: size * 0.18, y: -size * 0.18)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("ClipShelf logo")
    }
}
