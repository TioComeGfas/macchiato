import SwiftUI

/// Laid out like System Settings. It uses only system containers and controls,
/// so that it always has the look of the macOS version it runs on.
struct MainView: View {
    let activation: ActivationStore
    let preferences: PreferencesStore

    @State private var pane = MainPane.activation

    var body: some View {
        NavigationSplitView {
            List(MainPane.allCases, selection: $pane) { pane in
                Label {
                    Text(pane.title)
                } icon: {
                    IconTile(image: pane.icon, color: pane.color, size: 20)
                }
            }
            .toolbar(removing: .sidebarToggle)
            .navigationSplitViewColumnWidth(min: 210, ideal: 220, max: 280)
        } detail: {
            switch pane {
            case .activation: ActivationPane(store: activation)
            case .general: GeneralPane(store: preferences)
            }
        }
        .frame(minWidth: 680, minHeight: 440)
    }
}

enum MainPane: CaseIterable, Identifiable {
    case activation
    case general

    var id: Self { self }

    var title: String {
        switch self {
        case .activation: String(localized: "Keep Awake")
        case .general: String(localized: "General")
        }
    }

    var icon: Image {
        switch self {
        case .activation: Image(.cup(.strong))
        case .general: Image(systemName: "gearshape")
        }
    }

    var color: Color {
        switch self {
        case .activation: .blue
        case .general: .gray
        }
    }
}
