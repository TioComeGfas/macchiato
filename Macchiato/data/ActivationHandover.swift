import AppKit

/// Passes the activation from one process of the app to the one that replaces it. Both follow the
/// same record: the new process says when it is ready, and the previous one has the last word.
struct ActivationHandover {
    enum Outcome {
        /// The app was not launched to replace another process.
        case notOffered
        case accepted
        /// The previous process goes on, so this one must quit.
        case rejected
    }

    private enum Phase: String, Codable {
        case offered, ready, refused, confirmed, cancelled
    }

    private struct Record: Codable {
        let predecessor: pid_t
        let isActive: Bool
        let until: Date?
        var phase: Phase
    }

    private static let key = "ActivationHandover"
    private static let pollingInterval = Duration.milliseconds(20)

    private let defaults: UserDefaults
    private let processID: pid_t
    private let timeout: Duration
    private let isRunning: (pid_t) -> Bool

    init(
        defaults: UserDefaults = .standard,
        processID: pid_t = ProcessInfo.processInfo.processIdentifier,
        timeout: Duration = .seconds(15),
        isRunning: @escaping (pid_t) -> Bool = Self.isAnotherInstance
    ) {
        self.defaults = defaults
        self.processID = processID
        self.timeout = timeout
        self.isRunning = isRunning
    }

    /// True when a living process waits for this one to replace it.
    var isOffered: Bool { record.map { isRunning($0.predecessor) } ?? false }

    /// `launch` starts the new process and returns how to know whether it is still alive.
    /// True when the new process has taken over and this one must quit.
    func offer(
        _ state: ActivationState, canLeave: () -> Bool, launch: () async throws -> (() -> Bool)
    ) async throws -> Bool {
        var until: Date?
        if case .active(let expiration) = state { until = expiration }
        record = Record(predecessor: processID, isActive: state.isActive, until: until, phase: .offered)
        do {
            let isAlive = try await launch()
            let deadline = ContinuousClock.now + timeout
            while isAlive(), record?.phase != .refused {
                if record?.phase == .ready, canLeave() {
                    advance(to: .confirmed)
                    return true
                }
                if record?.phase == .ready || ContinuousClock.now > deadline {
                    // The new process removes the record when it quits.
                    advance(to: .cancelled)
                    return false
                }
                try await Task.sleep(for: Self.pollingInterval)
            }
        } catch {
            record = nil
            throw error
        }
        record = nil
        return false
    }

    /// `restore` returns false when the activation cannot go on in this process.
    func accept(restore: (ActivationState) -> Bool) async -> Outcome {
        guard isOffered, let offer = record else { return .notOffered }
        guard offer.phase == .offered else {
            record = nil
            return .rejected
        }
        guard restore(offer.isActive ? .active(until: offer.until) : .inactive) else {
            advance(to: .refused)
            return .rejected
        }
        advance(to: .ready)
        let deadline = ContinuousClock.now + timeout
        while record?.phase == .ready, isRunning(offer.predecessor), ContinuousClock.now < deadline {
            try? await Task.sleep(for: Self.pollingInterval)
        }
        let isAccepted = record?.phase == .confirmed || !isRunning(offer.predecessor)
        record = nil
        return isAccepted ? .accepted : .rejected
    }

    private var record: Record? {
        get { defaults.data(forKey: Self.key).flatMap { try? JSONDecoder().decode(Record.self, from: $0) } }
        nonmutating set { defaults.set(newValue.flatMap { try? JSONEncoder().encode($0) }, forKey: Self.key) }
    }

    private func advance(to phase: Phase) {
        record?.phase = phase
    }

    private nonisolated static func isAnotherInstance(_ processID: pid_t) -> Bool {
        processID != ProcessInfo.processInfo.processIdentifier
            && NSRunningApplication(processIdentifier: processID)?.bundleIdentifier == Bundle.main.bundleIdentifier
    }
}
