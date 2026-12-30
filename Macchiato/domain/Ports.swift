import Foundation

/// Keeps the display, and therefore the Mac, awake.
protocol PowerAssertion: AnyObject {
    /// Does nothing when the assertion is already held.
    func hold() throws
    func release()
    /// Tells macOS that the user is present, which also postpones the screen saver.
    func declareUserActivity()
}

protocol UserSession: AnyObject {
    /// False while another macOS user is using the screen.
    var isInForeground: Bool { get }
    /// True while the screen saver or the login window is in front.
    var isScreenSaverRunning: Bool { get }
    var onChange: (() -> Void)? { get set }
}

protocol ActivationNotifier {
    /// `seconds` is nil when the activation has no expiration.
    func activated(seconds: TimeInterval?)
    func deactivated()
}

protocol ScheduledTask {
    func cancel()
}

protocol TaskScheduler {
    func schedule(after interval: TimeInterval, repeats: Bool, action: @escaping () -> Void) -> ScheduledTask
}

protocol Preferences: AnyObject {
    var showsPreferencesAtLaunch: Bool { get set }
    var activatesAtLaunch: Bool { get set }
    var defaultDuration: ActivationDuration { get set }
}

enum LoginItemStatus {
    case disabled
    case enabled
    case requiresApproval
}

protocol LoginItem {
    var status: LoginItemStatus { get }
    func enable() throws
    func disable() throws
}
