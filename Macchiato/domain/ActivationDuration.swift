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

    var title: String { title(locale: .current) }

    /// The system names the units, with the plurals and digits of each language.
    func title(locale: Locale) -> String {
        guard self != .indefinitely else { return String(localized: "Indefinitely") }
        return Duration.seconds(seconds)
            .formatted(.units(allowed: [.hours, .minutes], width: .wide).locale(locale))
    }
}
