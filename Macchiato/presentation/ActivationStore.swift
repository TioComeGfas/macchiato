import Foundation
import Observation
import OSLog

@Observable
final class ActivationStore {
    private static let renewalInterval: TimeInterval = 10

    private(set) var state = ActivationState.inactive {
        didSet {
            strength = state.strength(now: now())
            onStateChange?(state)
        }
    }
    /// Weakens as the activation runs out; nil while inactive.
    private(set) var strength: CoffeeStrength?
    /// Also called when only the strength changes.
    var onStateChange: ((ActivationState) -> Void)?

    private let power: PowerAssertion
    private let session: UserSession
    private let preferences: Preferences
    private let notifier: ActivationNotifier
    private let scheduler: TaskScheduler
    private let now: () -> Date
    private let logger = Logger(subsystem: "cl.tiocomegfas.app.macchiato", category: "activation")

    private var renewal: ScheduledTask?
    private var expiration: ScheduledTask?

    init(power: PowerAssertion, session: UserSession, preferences: Preferences,
         notifier: ActivationNotifier, scheduler: TaskScheduler, now: @escaping () -> Date = Date.init) {
        self.power = power
        self.session = session
        self.preferences = preferences
        self.notifier = notifier
        self.scheduler = scheduler
        self.now = now
        session.onChange = { [weak self] in self?.renew() }
    }

    func start() {
        if preferences.activatesAtLaunch, !state.isActive { toggle() }
    }

    func toggle() {
        if state.isActive {
            deactivate()
        } else {
            activate(seconds: preferences.defaultDuration.seconds)
        }
    }

    /// Zero or less means that the activation never expires.
    func activate(seconds: TimeInterval) {
        let duration = seconds > 0 ? seconds : nil
        if begin(until: duration.map { now() + $0 }) { notifier.activated(seconds: duration) }
    }

    /// Goes on with the activation of a previous process, which already announced it.
    /// False when macOS refuses to stay awake.
    func restore(_ state: ActivationState) -> Bool {
        guard case .active(let until) = state else { return true }
        return begin(until: until)
    }

    /// False when macOS refuses to stay awake.
    private func begin(until: Date?) -> Bool {
        guard !session.isInForeground || keepAwake() else { return false }

        cancelTasks()
        renewal = scheduler.schedule(after: Self.renewalInterval, repeats: true) { [weak self] in self?.renew() }
        if let until {
            let remaining = max(0, until.timeIntervalSince(now()))
            expiration = scheduler.schedule(after: remaining, repeats: false) { [weak self] in self?.deactivate() }
        }
        state = .active(until: until)
        return true
    }

    func deactivate() {
        guard state.isActive else { return }
        cancelTasks()
        power.release()
        state = .inactive
        notifier.deactivated()
    }

    private func renew() {
        guard case .active(let until) = state else { return }
        // Timers stop while the Mac sleeps, so the expiration may be overdue.
        if let until, now() >= until {
            deactivate()
            return
        }
        if session.isInForeground {
            _ = keepAwake()
        } else {
            power.release()
        }
        let current = state.strength(now: now())
        if current != strength {
            strength = current
            onStateChange?(state)
        }
    }

    private func keepAwake() -> Bool {
        do {
            try power.hold()
        } catch {
            logger.error("Could not keep the Mac awake: \(error)")
            return false
        }
        // Declaring activity would dismiss the screen saver.
        if !session.isScreenSaverRunning { power.declareUserActivity() }
        return true
    }

    private func cancelTasks() {
        renewal?.cancel()
        expiration?.cancel()
        renewal = nil
        expiration = nil
    }
}
