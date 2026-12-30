import Foundation

enum CoffeeStrength: CaseIterable {
    case light
    case medium
    case strong
    case extraStrong

    init(remaining: TimeInterval?) {
        switch remaining {
        case nil: self = .extraStrong
        case let seconds? where seconds <= 15 * 60: self = .light
        case let seconds? where seconds <= 60 * 60: self = .medium
        default: self = .strong
        }
    }
}
