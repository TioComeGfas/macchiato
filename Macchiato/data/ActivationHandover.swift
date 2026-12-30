import Foundation

/// Passes the activation from one process of the app to the one that replaces it.
struct ActivationHandover {
    private static let key = "ActivationHandover"
    /// An older record belongs to a relaunch that never happened.
    private static let validity: TimeInterval = 30

    private struct Record: Codable {
        let savedAt: Date
        let isActive: Bool
        let until: Date?
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func save(_ state: ActivationState, now: Date = Date()) {
        var until: Date?
        if case .active(let expiration) = state { until = expiration }
        let record = Record(savedAt: now, isActive: state.isActive, until: until)
        defaults.set(try? JSONEncoder().encode(record), forKey: Self.key)
    }

    /// True until the new process has taken over.
    var isPending: Bool { defaults.data(forKey: Self.key) != nil }

    /// False when the app was not launched to replace another process. The record is removed after
    /// `restore`, because the previous process quits as soon as it is gone.
    func takeOver(now: Date = Date(), restore: (ActivationState) -> Void) -> Bool {
        guard let data = defaults.data(forKey: Self.key) else { return false }
        defer { defaults.removeObject(forKey: Self.key) }
        guard let record = try? JSONDecoder().decode(Record.self, from: data),
              (0...Self.validity).contains(now.timeIntervalSince(record.savedAt)) else { return false }
        restore(record.isActive ? .active(until: record.until) : .inactive)
        return true
    }
}
