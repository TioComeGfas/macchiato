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
