import SwiftUI

/// White symbol on a colored rounded square, like the icons of System Settings.
struct IconTile: View {
    let image: Image
    let color: Color
    let size: CGFloat

    var body: some View {
        image
            .resizable()
            .scaledToFit()
            .foregroundStyle(.white)
            .padding(size * 0.14)
            .frame(width: size, height: size)
            .background(color.gradient, in: .rect(cornerRadius: size * 0.24, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// First card of a pane.
struct PaneHeader: View {
    let image: Image
    let color: Color
    let title: LocalizedStringKey
    let message: LocalizedStringKey

    var body: some View {
        VStack(spacing: 6) {
            IconTile(image: image, color: color, size: 52)
                .padding(.bottom, 4)
            Text(title)
                .font(.title2.bold())
            Text(message)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}
