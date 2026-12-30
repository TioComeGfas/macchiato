import Foundation

/// Durations offered to the user, from the longest to the shortest.
/// The raw value is the number of minutes, as persisted.
enum ActivationDuration: Int, CaseIterable, Identifiable {
    case indefinitely = 0
    case fiveHours = 300
    case twoHours = 120
    case oneHour = 60
    case thirtyMinutes = 30
    case fifteenMinutes = 15
    case tenMinutes = 10
    case fiveMinutes = 5

    var id: Int { rawValue }

    /// Zero means that the activation never expires.
    var seconds: TimeInterval { TimeInterval(rawValue * 60) }

    /// Strength of a cup just served with this duration.
    var strength: CoffeeStrength { CoffeeStrength(remaining: self == .indefinitely ? nil : seconds) }

    var title: String {
        switch self {
        case .indefinitely: String(localized: "Indefinitely")
        case .fiveMinutes: String(localized: "5 minutes")
        case .tenMinutes: String(localized: "10 minutes")
        case .fifteenMinutes: String(localized: "15 minutes")
        case .thirtyMinutes: String(localized: "30 minutes")
        case .oneHour: String(localized: "1 hour")
        case .twoHours: String(localized: "2 hours")
        case .fiveHours: String(localized: "5 hours")
        }
    }
}
