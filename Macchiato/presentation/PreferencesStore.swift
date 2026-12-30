import Foundation
import Observation

@Observable
final class PreferencesStore {
    var showsPreferencesAtLaunch: Bool {
        didSet { preferences.showsPreferencesAtLaunch = showsPreferencesAtLaunch }
    }
    var activatesAtLaunch: Bool {
        didSet { preferences.activatesAtLaunch = activatesAtLaunch }
    }
    var defaultDuration: ActivationDuration {
        didSet { preferences.defaultDuration = defaultDuration }
    }
    private(set) var startsAtLogin = false
    private(set) var loginItemMessage: String?

    private let preferences: Preferences
    private let loginItem: LoginItem

    init(preferences: Preferences, loginItem: LoginItem) {
        self.preferences = preferences
        self.loginItem = loginItem
        showsPreferencesAtLaunch = preferences.showsPreferencesAtLaunch
        activatesAtLaunch = preferences.activatesAtLaunch
        defaultDuration = preferences.defaultDuration
        refreshLoginItem()
    }

    /// The user can also change it in System Settings.
    func refreshLoginItem() {
        let status = loginItem.status
        startsAtLogin = status != .disabled
        loginItemMessage = status == .requiresApproval
            ? String(localized: "Allow Macchiato in System Settings › General › Login Items.")
            : nil
    }

    func setStartsAtLogin(_ enabled: Bool) {
        do {
            if enabled { try loginItem.enable() } else { try loginItem.disable() }
            refreshLoginItem()
        } catch {
            refreshLoginItem()
            loginItemMessage = String(localized: "The login item could not be changed: \(error.localizedDescription)")
        }
    }
}
