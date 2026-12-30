import Foundation

/// How much caffeine is left in the cup. An activation without expiration is the strongest coffee.
enum CoffeeStrength: CaseIterable {
    case light
    case medium
    case strong
    case extraStrong

    /// `remaining` is nil when the activation has no expiration.
    init(remaining: TimeInterval?) {
        switch remaining {
        case nil: self = .extraStrong
        case let seconds? where seconds <= 15 * 60: self = .light
        case let seconds? where seconds <= 60 * 60: self = .medium
        default: self = .strong
        }
    }
}
