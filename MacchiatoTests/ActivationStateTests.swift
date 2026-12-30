import Foundation
import Testing
@testable import Macchiato

@MainActor
struct ActivationStateTests {
    let now = Date(timeIntervalSinceReferenceDate: 0)

    @Test(arguments: [
        (18_000.0, "05:00 left"), (3_660, "01:01 left"), (3_600, "01:00 left"),
        (3_599, "59 minutes left"), (60, "1 minutes left"), (59, "59 seconds left"), (-5, "0 seconds left")
    ])
    func RF06_remainingTime(seconds: TimeInterval, text: String) {
        #expect(ActivationState.active(until: now + seconds).statusText(now: now) == text)
    }

    @Test func RF06_withoutExpirationOrInactive() {
        #expect(ActivationState.active(until: nil).statusText(now: now) == "Macchiato is active")
        #expect(ActivationState.inactive.statusText(now: now) == nil)
    }

    @Test(arguments: [
        (1.0, CoffeeStrength.light), (900, .light), (901, .medium), (3_600, .medium), (3_601, .strong)
    ])
    func RF04_strengthFollowsTheRemainingTime(seconds: TimeInterval, strength: CoffeeStrength) {
        #expect(ActivationState.active(until: now + seconds).strength(now: now) == strength)
    }

    @Test func RF04_withoutExpirationIsTheStrongest() {
        #expect(ActivationState.active(until: nil).strength(now: now) == .extraStrong)
        #expect(ActivationState.inactive.strength(now: now) == nil)
    }

    @Test func RF05_offersTheOriginalDurations() {
        #expect(ActivationDuration.allCases.map(\.seconds) == [0, 300, 600, 900, 1800, 3600, 7200, 18000])
    }
}
