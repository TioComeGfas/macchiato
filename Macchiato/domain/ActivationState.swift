import Foundation

enum ActivationState: Equatable {
    case inactive
    /// `until` is nil when the activation has no expiration.
    case active(until: Date?)

    var isActive: Bool { self != .inactive }

    /// Nil while inactive.
    func strength(now: Date) -> CoffeeStrength? {
        guard case .active(let until) = self else { return nil }
        return CoffeeStrength(remaining: until?.timeIntervalSince(now))
    }

    /// Text of the menu item that describes the activation; nil while inactive.
    func statusText(now: Date, bundle: Bundle = .main, locale: Locale = .current) -> String? {
        switch self {
        case .inactive:
            return nil
        case .active(until: nil):
            return String(localized: "Macchiato is active", bundle: bundle, locale: locale)
        case .active(until: let expiration?):
            let seconds = max(0, Int(expiration.timeIntervalSince(now)))
            if seconds >= 3600 {
                let time = String(format: "%02d:%02d", seconds / 3600, seconds % 3600 / 60)
                return String(localized: "\(time) left", bundle: bundle, locale: locale)
            }
            if seconds >= 60 {
                return String(localized: "\(seconds / 60) minutes left", bundle: bundle, locale: locale)
            }
            return String(localized: "\(seconds) seconds left", bundle: bundle, locale: locale)
        }
    }
}
