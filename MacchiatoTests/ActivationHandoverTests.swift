import Foundation
import Testing
@testable import Macchiato

/// Runs both processes of a relaunch over the same preferences.
@MainActor
final class ActivationHandoverTests {
    private static let predecessorID: pid_t = 100

    private let suite = "handover-\(UUID())"
    private let defaults: UserDefaults
    private var isPredecessorRunning = true
    private var isSuccessorAlive = true
    private var restored: [ActivationState] = []
    private var outcome: ActivationHandover.Outcome?

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suite))
    }

    deinit { UserDefaults().removePersistentDomain(forName: suite) }

    private func handover(timeout: Duration = .seconds(5)) -> ActivationHandover {
        ActivationHandover(defaults: defaults, processID: Self.predecessorID, timeout: timeout,
                           isRunning: { [unowned self] in $0 == Self.predecessorID && isPredecessorRunning })
    }

    private func relaunch(
        _ state: ActivationState, canRestore: Bool = true, canLeave: Bool = true
    ) async throws -> Bool {
        var successor: Task<Void, Never>?
        let isReplaced = try await handover().offer(state, canLeave: { canLeave }, launch: {
            successor = Task {
                outcome = await handover().accept {
                    restored.append($0)
                    return canRestore
                }
            }
            return { true }
        })
        await successor?.value
        return isReplaced
    }

    @Test(arguments: [
        ActivationState.inactive, .active(until: nil), .active(until: Date(timeIntervalSinceReferenceDate: 300))
    ])
    func RF17_theNewProcessTakesOver(state: ActivationState) async throws {
        #expect(try await relaunch(state))
        #expect(outcome == .accepted)
        #expect(restored == [state])
        #expect(!handover().isOffered)
    }

    @Test func RF17_thePreviousProcessGoesOnIfTheUserDidSomethingMeanwhile() async throws {
        #expect(try await !relaunch(.active(until: nil), canLeave: false))
        #expect(outcome == .rejected)
        #expect(!handover().isOffered)
    }

    @Test func RF17_thePreviousProcessGoesOnIfTheNewOneCannotStayAwake() async throws {
        #expect(try await !relaunch(.active(until: nil), canRestore: false))
        #expect(outcome == .rejected)
        #expect(!handover().isOffered)
    }

    @Test func RF17_aFailedLaunchLeavesNoRecord() async {
        await #expect(throws: FakeError.self) {
            try await handover().offer(.active(until: nil), canLeave: { true }, launch: { throw FakeError() })
        }
        #expect(!handover().isOffered)
    }

    @Test func RF17_aNewProcessThatDiesLeavesNoRecord() async throws {
        #expect(try await !handover().offer(.active(until: nil), canLeave: { true }, launch: { { false } }))
        #expect(!handover().isOffered)
    }

    @Test func RF17_aNewProcessThatIsTooLateQuits() async throws {
        let isReplaced = try await handover(timeout: .milliseconds(50))
            .offer(.active(until: nil), canLeave: { true }, launch: { { true } })
        #expect(!isReplaced)
        #expect(await handover().accept { _ in true } == .rejected)
        #expect(!handover().isOffered)
    }

    @Test func RF17_aRecordOfADeadProcessIsIgnored() async throws {
        _ = try await handover(timeout: .milliseconds(50))
            .offer(.active(until: nil), canLeave: { true }, launch: { { true } })
        isPredecessorRunning = false
        #expect(!handover().isOffered)
        #expect(await handover().accept { _ in true } == .notOffered)
    }
}
