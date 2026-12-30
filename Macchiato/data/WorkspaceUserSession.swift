import AppKit

final class WorkspaceUserSession: NSObject, UserSession {
    private static let screenSaverBundleIDs = ["com.apple.ScreenSaver.Engine", "com.apple.loginwindow"]

    /// macOS only notifies the changes, and the app may start while another user is using the screen.
    private(set) var isInForeground = isOnConsole(CGSessionCopyCurrentDictionary() as? [String: Any])
    var onChange: (() -> Void)?

    var isScreenSaverRunning: Bool {
        guard let bundleID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier else { return false }
        return Self.screenSaverBundleIDs.contains(bundleID)
    }

    static func isOnConsole(_ session: [String: Any]?) -> Bool {
        session?[kCGSessionOnConsoleKey] as? Bool ?? true
    }

    override init() {
        super.init()
        let center = NSWorkspace.shared.notificationCenter
        center.addObserver(self, selector: #selector(didResignActive),
                           name: NSWorkspace.sessionDidResignActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(didBecomeActive),
                           name: NSWorkspace.sessionDidBecomeActiveNotification, object: nil)
    }

    @objc private func didResignActive() {
        isInForeground = false
        onChange?()
    }

    @objc private func didBecomeActive() {
        isInForeground = true
        onChange?()
    }
}
