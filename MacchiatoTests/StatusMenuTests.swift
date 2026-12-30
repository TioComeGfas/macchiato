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
        let menu = StatusMenu(store: store, onOpenWindow: {})
        let actions = [String(localized: "Activate for"), String(localized: "Open Macchiato"),
                       String(localized: "Quit")]
        #expect(visibleTitles(menu) == actions)
        store.activate(seconds: 0)
        menu.menuNeedsUpdate(menu)
        #expect(visibleTitles(menu) == [String(localized: "Macchiato is active")] + actions)
    }

    @Test func RF05_activatesForTheChosenDuration() throws {
        let menu = StatusMenu(store: store, onOpenWindow: {})
        let durations = try #require(menu.item(withTitle: String(localized: "Activate for"))?.submenu)
        #expect(durations.items.map(\.title) == ActivationDuration.allCases.map(\.title))
        durations.performActionForItem(at: 0)
        #expect(store.state == .active(until: nil))
        durations.performActionForItem(at: 1)
        #expect(store.state != .active(until: nil))
        #expect(store.state.isActive)
    }

    @Test func RF05_opensTheWindow() {
        var opened = 0
        let menu = StatusMenu(store: store, onOpenWindow: { opened += 1 })
        menu.performActionForItem(at: menu.indexOfItem(withTitle: String(localized: "Open Macchiato")))
        #expect(opened == 1)
    }
}
