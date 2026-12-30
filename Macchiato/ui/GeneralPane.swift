import SwiftUI

struct GeneralPane: View {
    @Bindable var store: PreferencesStore

    var body: some View {
        Form {
            Section {
                PaneHeader(
                    image: Image(systemName: "gearshape"),
                    color: .gray,
                    title: "General",
                    message: "Choose how Macchiato starts and how long it stays active."
                )
            }
            Section {
                Picker("Default duration", selection: $store.defaultDuration) {
                    ForEach(ActivationDuration.allCases) { Text($0.title).tag($0) }
                }
            }
            Section {
                Toggle(isOn: startsAtLogin) {
                    Text("Automatically start Macchiato at login")
                    if let message = store.loginItemMessage { Text(message) }
                }
                Toggle("Activate Macchiato at launch", isOn: $store.activatesAtLaunch)
                Toggle("Show this window at launch", isOn: $store.showsWindowAtLaunch)
            }
        }
        .formStyle(.grouped)
    }

    private var startsAtLogin: Binding<Bool> {
        Binding(get: { store.startsAtLogin }, set: { store.setStartsAtLogin($0) })
    }
}
