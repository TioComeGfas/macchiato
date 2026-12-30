import AppKit
import Testing
@testable import Macchiato

@MainActor
struct StatusMenuTests {
    let store = ActivationStore(power: FakePowerAssertion(), session: FakeUserSession(), preferences: FakePreferences(),
                                notifier: FakeNotifier(), scheduler: FakeScheduler())

    private func visibleTitles(_ menu: NSMenu) -> [String] {
        menu.items.filter { !$0.isHidden && !$0.isSeparatorItem }.map(\.title)
    }

    @Test func RF05_showsTheStatusOnlyWhileActive() {
        let menu = StatusMenu(store: store, onShowPreferences: {})
        let actions = ["About Macchiato", "Preferences…", "Activate for", "Quit"]
        #expect(visibleTitles(menu) == actions)
        store.activate(seconds: 0)
        menu.menuNeedsUpdate(menu)
        #expect(visibleTitles(menu) == ["Macchiato is active"] + actions)
    }

    @Test func RF05_activatesForTheChosenDuration() throws {
        let menu = StatusMenu(store: store, onShowPreferences: {})
        let durations = try #require(menu.item(withTitle: "Activate for")?.submenu)
        #expect(durations.items.map(\.title) == ["Indefinitely", "5 minutes", "10 minutes", "15 minutes",
                                                 "30 minutes", "1 hour", "2 hours", "5 hours"])
        durations.performActionForItem(at: 0)
        #expect(store.state == .active(until: nil))
        durations.performActionForItem(at: 1)
        #expect(store.state != .active(until: nil))
        #expect(store.state.isActive)
    }

    @Test func RF05_opensThePreferences() {
        var opened = 0
        let menu = StatusMenu(store: store, onShowPreferences: { opened += 1 })
        menu.performActionForItem(at: menu.indexOfItem(withTitle: "Preferences…"))
        #expect(opened == 1)
    }
}
