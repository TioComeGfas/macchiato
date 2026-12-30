import SwiftUI

enum ProjectLink {
    static let repository = "https://github.com/TioComeGfas/macchiato"
    /// HEAD is the default branch of the repository.
    static let contributing = repository + "/blob/HEAD/CONTRIBUTING.md"
}

struct AboutPane: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        Form {
            Section {
                VStack(spacing: 6) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 72, height: 72)
                        .accessibilityHidden(true)
                    Text(verbatim: "Macchiato")
                        .font(.title2.bold())
                    Text("Version \(version)")
                        .foregroundStyle(.secondary)
                    Text("Open source")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            Section {
                row("Source code on GitHub", "chevron.left.forwardslash.chevron.right", .black) {
                    open(ProjectLink.repository)
                }
                row("Contribute", "heart.fill", .pink) {
                    open(ProjectLink.contributing)
                }
            }
            Section {
                ActionRow(
                    title: String(localized: "License and credits"),
                    icon: Image(systemName: "doc.text.fill"),
                    color: .gray,
                    accessory: "chevron.right"
                ) { NSApp.orderFrontStandardAboutPanel(nil) }
            }
        }
        .formStyle(.grouped)
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    private func row(_ title: LocalizedStringResource, _ symbol: String, _ color: Color,
                     action: @escaping () -> Void) -> some View {
        ActionRow(title: String(localized: title), icon: Image(systemName: symbol), color: color,
                  accessory: "arrow.up.right", action: action)
            .accessibilityAddTraits(.isLink)
    }

    private func open(_ address: String) {
        guard let url = URL(string: address) else { return }
        openURL(url)
    }
}
