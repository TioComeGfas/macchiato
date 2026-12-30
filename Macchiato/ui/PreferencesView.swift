import SwiftUI

struct PreferencesView: View {
    @Bindable var store: PreferencesStore
    let onClose: () -> Void
    let onQuit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 16) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 72, height: 72)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 8) {
                    Text("""
                        Macchiato is now running. You can find its icon in the right side of your menu bar. \
                        Click it to disable automatic sleep, and click it again to go back.
                        """)
                    Text("Right-click (or ⌘-click) the menu bar icon to show the Macchiato menu.")
                }
                .fixedSize(horizontal: false, vertical: true)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Toggle("Automatically start Macchiato at login", isOn: Binding(
                    get: { store.startsAtLogin },
                    set: { store.setStartsAtLogin($0) }
                ))
                if let message = store.loginItemMessage {
                    Text(message)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Toggle("Activate Macchiato at launch", isOn: $store.activatesAtLaunch)
                Toggle("Show this message when starting Macchiato", isOn: $store.showsPreferencesAtLaunch)
                Picker("Default duration:", selection: $store.defaultDuration) {
                    ForEach(ActivationDuration.allCases) { Text($0.title).tag($0) }
                }
                .fixedSize()
            }

            HStack {
                Button("Quit", action: onQuit)
                Spacer()
                Button("Close", action: onClose)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 480)
    }
}
