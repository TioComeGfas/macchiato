import Foundation

protocol PowerAssertion: AnyObject {
    func hold() throws
    func release()
    /// Tells macOS that the user is present, which also postpones the screen saver.
    func declareUserActivity()
}

protocol UserSession: AnyObject {
    var isInForeground: Bool { get }
    var isScreenSaverRunning: Bool { get }
    var onChange: (() -> Void)? { get set }
}

protocol ActivationNotifier {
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
    var showsWindowAtLaunch: Bool { get set }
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
