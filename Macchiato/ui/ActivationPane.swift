import SwiftUI

/// Current state and the controls that change it.
struct ActivationPane: View {
    let store: ActivationStore

    var body: some View {
        Form {
            Section {
                PaneHeader(
                    image: Image(.cup(store.strength)),
                    color: store.state.isActive ? .blue : .gray,
                    title: store.state.isActive ? "Your Mac will stay awake" : "Your Mac can go to sleep",
                    message: "Prevents your Mac from going to sleep, dimming the screen or starting the screen saver."
                )
            }
            Section {
                Toggle(isOn: isActive) {
                    Text("Keep Awake")
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(store.state.statusText(now: context.date) ?? String(localized: "Macchiato is off"))
                            .monospacedDigit()
                    }
                }
            }
            Section("Activate for") {
                ForEach(ActivationDuration.allCases) { duration in
                    DurationRow(duration: duration) { store.activate(seconds: duration.seconds) }
                }
            }
        }
        .formStyle(.grouped)
    }

    private var isActive: Binding<Bool> {
        Binding(
            get: { store.state.isActive },
            set: { if $0 != store.state.isActive { store.toggle() } }
        )
    }
}

private struct DurationRow: View {
    let duration: ActivationDuration
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                IconTile(image: Image(.cup(duration.strength)), color: .blue, size: 24)
                Text(duration.title)
                Spacer()
                Image(systemName: "play.fill")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
