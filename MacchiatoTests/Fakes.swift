import Foundation
@testable import Macchiato

struct FakeError: Error {}

@MainActor
final class FakePowerAssertion: PowerAssertion {
    var isHeld = false
    var failsToHold = false
    var declaredActivities = 0

    func hold() throws {
        if failsToHold { throw FakeError() }
        isHeld = true
    }
    func release() { isHeld = false }
    func declareUserActivity() { declaredActivities += 1 }
}

@MainActor
final class FakeUserSession: UserSession {
    var isInForeground = true { didSet { onChange?() } }
    var isScreenSaverRunning = false
    var onChange: (() -> Void)?
}

@MainActor
final class FakeNotifier: ActivationNotifier {
    var events: [String] = []
    func activated(seconds: TimeInterval?) { events.append("on \(seconds.map { String(Int($0)) } ?? "-")") }
    func deactivated() { events.append("off") }
}

@MainActor
final class FakePreferences: Preferences {
    var showsPreferencesAtLaunch = true
    var activatesAtLaunch = false
    var defaultDuration = ActivationDuration.indefinitely
}

@MainActor
final class FakeLoginItem: LoginItem {
    var status = LoginItemStatus.disabled
    var statusAfterEnabling = LoginItemStatus.enabled
    var fails = false

    func enable() throws {
        if fails { throw FakeError() }
        status = statusAfterEnabling
    }
    func disable() throws {
        if fails { throw FakeError() }
        status = .disabled
    }
}

/// Virtual clock: `advance` runs the tasks that expire on the way.
@MainActor
final class FakeScheduler: TaskScheduler {
    final class Entry: ScheduledTask {
        var fireDate: Date
        let interval: TimeInterval
        let repeats: Bool
        let action: () -> Void
        var isCancelled = false

        init(fireDate: Date, interval: TimeInterval, repeats: Bool, action: @escaping () -> Void) {
            self.fireDate = fireDate
            self.interval = interval
            self.repeats = repeats
            self.action = action
        }
        func cancel() { isCancelled = true }
    }

    var now = Date(timeIntervalSinceReferenceDate: 0)
    var entries: [Entry] = []

    var pending: Int { entries.count { !$0.isCancelled } }

    func schedule(after interval: TimeInterval, repeats: Bool, action: @escaping () -> Void) -> ScheduledTask {
        let entry = Entry(fireDate: now + interval, interval: interval, repeats: repeats, action: action)
        entries.append(entry)
        return entry
    }

    func advance(_ interval: TimeInterval) {
        let end = now + interval
        while let next = entries.filter({ !$0.isCancelled && $0.fireDate <= end })
            .min(by: { $0.fireDate < $1.fireDate }) {
            now = next.fireDate
            if next.repeats { next.fireDate += next.interval } else { next.cancel() }
            next.action()
        }
        now = end
    }

    /// The Mac slept: time went by and no task ran.
    func sleep(_ interval: TimeInterval) {
        now += interval
        for entry in entries { entry.fireDate += interval }
    }
}
