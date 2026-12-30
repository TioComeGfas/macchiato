import SwiftUI

struct MainView: View {
    let activation: ActivationStore
    let preferences: PreferencesStore

    var body: some View {
        VStack(spacing: 20) {
            ActivationSection(store: activation)
            Divider()
            SettingsSection(store: preferences)
        }
        .padding(24)
        .frame(width: 420)
    }
}

/// Current state and the controls that change it.
private struct ActivationSection: View {
    let store: ActivationStore

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 4) {
                Image(systemName: store.state.isActive ? "cup.and.heat.waves.fill" : "cup.and.saucer")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 64)
                    .foregroundStyle(store.state.isActive ? Color.accentColor : .secondary)
                    .accessibilityHidden(true)
                Text(store.state.isActive ? "Your Mac will stay awake" : "Your Mac can go to sleep")
                    .font(.title2.bold())
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    Text(store.state.statusText(now: context.date) ?? String(localized: "Macchiato is off"))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }

            Button(action: store.toggle) {
                Text(store.state.isActive ? "Turn Off" : "Turn On")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.defaultAction)

            VStack(alignment: .leading, spacing: 8) {
                Text("Activate for").font(.headline)
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(ActivationDuration.allCases) { duration in
                        Button { store.activate(seconds: duration.seconds) } label: {
                            Text(duration.title)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
    }
}

private struct SettingsSection: View {
    @Bindable var store: PreferencesStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Settings").font(.headline)
            Picker("Default duration:", selection: $store.defaultDuration) {
                ForEach(ActivationDuration.allCases) { Text($0.title).tag($0) }
            }
            .fixedSize()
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
            Toggle("Show this window at launch", isOn: $store.showsWindowAtLaunch)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
