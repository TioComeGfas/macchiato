import AppKit
import Observation
import Testing
@testable import Macchiato

@MainActor
@Suite(.serialized)
struct MainWindowControllerTests {
    let loginItem = FakeLoginItem()
    let activation = ActivationStore(power: FakePowerAssertion(), session: FakeUserSession(),
                                     preferences: FakePreferences(), notifier: FakeNotifier(),
                                     scheduler: FakeScheduler())

    private func makeController() -> (MainWindowController, PreferencesStore) {
        let preferences = PreferencesStore(preferences: FakePreferences(), loginItem: loginItem)
        return (MainWindowController(activation: activation, preferences: preferences), preferences)
    }

    @Test func RF07_refreshesTheLoginItemWhenTheWindowIsFocusedAgain() {
        loginItem.status = .requiresApproval
        let (controller, preferences) = makeController()
        loginItem.status = .enabled
        controller.windowDidBecomeKey(Notification(name: NSWindow.didBecomeKeyNotification))
        #expect(preferences.loginItemMessage == nil)
    }

    @Test func RF14_theWindowObservesTheActivation() {
        nonisolated(unsafe) var changed = false
        withObservationTracking { _ = activation.state } onChange: { changed = true }
        activation.toggle()
        #expect(changed)
    }

    @Test func RF15_isInTheDockOnlyWhileTheWindowIsOpen() {
        let (controller, _) = makeController()
        controller.show()
        #expect(controller.window.isVisible)
        #expect(NSApp.activationPolicy() == .regular)
        controller.window.close()
        #expect(!controller.window.isVisible)
        #expect(NSApp.activationPolicy() == .accessory)
    }
}
