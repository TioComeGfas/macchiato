import Foundation

final class UserDefaultsPreferences: Preferences {
    private enum Key {
        static let suppressLaunchMessage = "SuppressLaunchMessage"
        static let activateOnLaunch = "ActivateOnLaunch"
        static let defaultDuration = "DefaultDuration"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var showsPreferencesAtLaunch: Bool {
        get { !defaults.bool(forKey: Key.suppressLaunchMessage) }
        set { defaults.set(!newValue, forKey: Key.suppressLaunchMessage) }
    }

    var activatesAtLaunch: Bool {
        get { defaults.bool(forKey: Key.activateOnLaunch) }
        set { defaults.set(newValue, forKey: Key.activateOnLaunch) }
    }

    var defaultDuration: ActivationDuration {
        get { ActivationDuration(rawValue: defaults.integer(forKey: Key.defaultDuration)) ?? .indefinitely }
        set { defaults.set(newValue.rawValue, forKey: Key.defaultDuration) }
    }
}
