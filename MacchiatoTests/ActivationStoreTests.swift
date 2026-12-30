import Foundation
import Testing
@testable import Macchiato

@MainActor
struct ActivationStoreTests {
    let power = FakePowerAssertion()
    let session = FakeUserSession()
    let preferences = FakePreferences()
    let notifier = FakeNotifier()
    let scheduler = FakeScheduler()
    let store: ActivationStore

    init() {
        store = ActivationStore(power: power, session: session, preferences: preferences, notifier: notifier,
                                scheduler: scheduler, now: { [scheduler] in scheduler.now })
    }

    @Test func RF01_toggleActivatesAndDeactivates() {
        store.toggle()
        #expect(store.state == .active(until: nil))
        store.toggle()
        #expect(store.state == .inactive)
    }

    @Test func RF01_toggleUsesTheDefaultDuration() {
        preferences.defaultDuration = .fiveMinutes
        store.toggle()
        #expect(store.state == .active(until: scheduler.now + 300))
    }

    @Test func RF02_holdsTheAssertionOnlyWhileActive() {
        store.activate(seconds: 0)
        #expect(power.isHeld)
        #expect(power.declaredActivities == 1)
        store.deactivate()
        #expect(!power.isHeld)
        #expect(scheduler.pending == 0)
    }

    @Test func RF17_restoresAnActivationWithoutAnnouncingItAgain() {
        #expect(store.restore(.active(until: scheduler.now + 300)))
        #expect(power.isHeld)
        #expect(notifier.events.isEmpty)
        scheduler.advance(300)
        #expect(store.state == .inactive)
        #expect(!power.isHeld)
        #expect(notifier.events == ["off"])
    }

    @Test func RF17_restoresActivationsWithoutExpirationAndIgnoresInactivity() {
        #expect(store.restore(.inactive))
        #expect(!power.isHeld)
        #expect(store.restore(.active(until: nil)))
        #expect(store.state == .active(until: nil))
        #expect(scheduler.pending == 1)
    }

    @Test func RF17_tellsWhenAnActivationCannotBeRestored() {
        power.failsToHold = true
        #expect(!store.restore(.active(until: nil)))
        #expect(store.state == .inactive)
    }

    @Test func RF02_renewsUserActivityEveryTenSeconds() {
        store.activate(seconds: 0)
        scheduler.advance(30)
        #expect(power.declaredActivities == 4)
    }

    @Test func RF02_staysInactiveWhenTheAssertionFails() {
        power.failsToHold = true
        store.activate(seconds: 0)
        #expect(store.state == .inactive)
        #expect(notifier.events.isEmpty)
        #expect(scheduler.pending == 0)
    }

    @Test func RF03_deactivatesWhenTheDurationEnds() {
        store.activate(seconds: 65)
        scheduler.advance(64)
        #expect(store.state.isActive)
        scheduler.advance(1)
        #expect(store.state == .inactive)
        #expect(!power.isHeld)
    }

    @Test(arguments: [0.0, -1, -60]) func RF03_nonPositiveDurationNeverExpires(seconds: TimeInterval) {
        store.activate(seconds: seconds)
        scheduler.advance(100_000)
        #expect(store.state == .active(until: nil))
    }

    @Test func RF03_newActivationReplacesTheDuration() {
        store.activate(seconds: 60)
        store.activate(seconds: 0)
        scheduler.advance(120)
        #expect(store.state == .active(until: nil))
    }

    @Test func RF03_expiresOnTheNextCycleIfTheMacSleptPastTheEnd() {
        store.activate(seconds: 300)
        scheduler.sleep(600)
        scheduler.advance(10)
        #expect(store.state == .inactive)
    }

    @Test func RF08_startActivatesOnlyIfConfigured() {
        store.start()
        #expect(store.state == .inactive)
        preferences.activatesAtLaunch = true
        preferences.defaultDuration = .oneHour
        store.start()
        #expect(store.state == .active(until: scheduler.now + 3600))
    }

    @Test func RF10_releasesInBackgroundAndResumesInForeground() {
        store.activate(seconds: 0)
        session.isInForeground = false
        #expect(!power.isHeld)
        #expect(store.state.isActive)
        scheduler.advance(30)
        #expect(!power.isHeld)
        #expect(power.declaredActivities == 1)
        session.isInForeground = true
        #expect(power.isHeld)
    }

    @Test func RF10_expiresWhileInBackground() {
        store.activate(seconds: 60)
        session.isInForeground = false
        scheduler.advance(60)
        session.isInForeground = true
        #expect(store.state == .inactive)
        #expect(!power.isHeld)
    }

    @Test func RF10_retriesTheAssertionAfterFailingToResume() {
        store.activate(seconds: 0)
        session.isInForeground = false
        power.failsToHold = true
        session.isInForeground = true
        #expect(!power.isHeld)
        power.failsToHold = false
        scheduler.advance(10)
        #expect(power.isHeld)
    }

    @Test func RF10_doesNotDeclareActivityDuringTheScreenSaver() {
        store.activate(seconds: 0)
        session.isScreenSaverRunning = true
        scheduler.advance(30)
        #expect(power.declaredActivities == 1)
    }

    @Test func RF12_notifiesActivationAndDeactivationOnce() {
        store.activate(seconds: 90)
        store.deactivate()
        store.deactivate()
        store.activate(seconds: 0)
        #expect(notifier.events == ["on 90", "off", "on -"])
    }

    @Test func RF04_theCupWeakensAsTimeRunsOut() {
        var strengths: [CoffeeStrength?] = []
        store.onStateChange = { [store] _ in strengths.append(store.strength) }
        store.activate(seconds: 7200)
        scheduler.advance(7200)
        #expect(strengths == [.strong, .medium, .light, nil])
    }

    @Test func RF04_reportsEveryStateChange() {
        var states: [ActivationState] = []
        store.onStateChange = { states.append($0) }
        store.activate(seconds: 0)
        store.deactivate()
        #expect(states == [.active(until: nil), .inactive])
    }
}
