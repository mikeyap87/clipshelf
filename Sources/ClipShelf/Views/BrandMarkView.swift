import SwiftUI

struct BrandMarkView: View {
    var size: CGFloat = 34

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.24)
                .fill(Color(red: 0.09, green: 0.10, blue: 0.13))

            RoundedRectangle(cornerRadius: size * 0.12)
                .fill(Color(red: 0.97, green: 0.95, blue: 0.90))
                .frame(width: size * 0.52, height: size * 0.62)
                .offset(y: size * 0.04)

            RoundedRectangle(cornerRadius: size * 0.08)
                .fill(Color(red: 0.86, green: 0.72, blue: 0.40))
                .frame(width: size * 0.30, height: size * 0.14)
                .offset(y: -size * 0.30)

            Image(systemName: "bolt.fill")
                .font(.system(size: size * 0.38, weight: .bold))
                .foregroundStyle(Color(red: 0.94, green: 0.36, blue: 0.23))
                .offset(y: size * 0.06)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("ClipShelf logo")
    }
}
