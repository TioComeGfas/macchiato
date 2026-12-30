import Foundation
import Testing
@testable import Macchiato

@MainActor
struct MemoryReclaimerTests {
    @MainActor
    final class Probe {
        var isBusy = false
        var relaunches = 0
    }

    let scheduler = FakeScheduler()
    let probe = Probe()
    let reclaimer: MemoryReclaimer

    init() {
        reclaimer = MemoryReclaimer(scheduler: scheduler, isBusy: { [probe] in probe.isBusy },
                                    relaunch: { [probe] in probe.relaunches += 1 })
    }

    @Test func RF17_relaunchesOnceAWhileAfterClosingTheWindow() {
        reclaimer.windowVisibilityChanged(false)
        scheduler.advance(4)
        #expect(probe.relaunches == 0)
        scheduler.advance(60)
        #expect(probe.relaunches == 1)
    }

    @Test func RF17_openingTheWindowAgainCancelsIt() {
        reclaimer.windowVisibilityChanged(false)
        reclaimer.windowVisibilityChanged(true)
        scheduler.advance(60)
        #expect(probe.relaunches == 0)
    }

    @Test func RF17_waitsUntilTheUserFinishes() {
        probe.isBusy = true
        reclaimer.windowVisibilityChanged(false)
        scheduler.advance(20)
        #expect(probe.relaunches == 0)
        probe.isBusy = false
        scheduler.advance(5)
        #expect(probe.relaunches == 1)
    }
}

@MainActor
struct ActivationHandoverTests {
    let now = Date(timeIntervalSinceReferenceDate: 0)

    @Test(arguments: [
        ActivationState.inactive, .active(until: nil), .active(until: Date(timeIntervalSinceReferenceDate: 300))
    ])
    func RF17_passesTheStateOnlyOnce(state: ActivationState) throws {
        let name = "handover-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let handover = ActivationHandover(defaults: defaults)
        handover.save(state, now: now)
        var restored: [ActivationState] = []
        let restore: (ActivationState) -> Void = {
            #expect(handover.isPending)
            restored.append($0)
        }
        #expect(handover.takeOver(now: now + 1, restore: restore))
        #expect(!handover.isPending)
        #expect(!handover.takeOver(now: now + 1, restore: restore))
        #expect(restored == [state])
    }

    @Test func RF17_ignoresAnOldRecord() throws {
        let name = "handover-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let handover = ActivationHandover(defaults: defaults)
        handover.save(.active(until: nil), now: now)
        #expect(!handover.takeOver(now: now + 31) { _ in Issue.record("Restored an old record") })
        #expect(!handover.isPending)
    }
}
