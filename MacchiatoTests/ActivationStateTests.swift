import Foundation
import Testing
@testable import Macchiato

@MainActor
struct ActivationStateTests {
    let now = Date(timeIntervalSinceReferenceDate: 0)

    private func bundle(_ language: String) throws -> Bundle {
        let path = try #require(Bundle.main.path(forResource: language, ofType: "lproj"))
        return try #require(Bundle(path: path))
    }

    @Test(arguments: [
        (18_000.0, "05:00 left", "Quedan 05:00"), (3_660, "01:01 left", "Quedan 01:01"),
        (3_599, "59 minutes left", "Quedan 59 minutos"), (60, "1 minute left", "Queda 1 minuto"),
        (59, "59 seconds left", "Quedan 59 segundos"), (1, "1 second left", "Queda 1 segundo"),
        (-5, "0 seconds left", "Quedan 0 segundos")
    ])
    func RF06_RF16_remainingTime(seconds: TimeInterval, english: String, spanish: String) throws {
        let state = ActivationState.active(until: now + seconds)
        #expect(state.statusText(now: now, bundle: try bundle("en")) == english)
        #expect(state.statusText(now: now, bundle: try bundle("es")) == spanish)
    }

    @Test(arguments: [
        ("ru", 120.0, "Осталось: 2 минуты"), ("ru", 300, "Осталось: 5 минут"), ("pl", 60, "Pozostało: 1 minuta"),
        ("ja", 300, "残り: 5分"), ("de", 18_000, "Verbleibend: 05:00")
    ])
    func RF16_remainingTimeFollowsTheLanguagePlurals(language: String, seconds: TimeInterval, text: String) throws {
        let state = ActivationState.active(until: now + seconds)
        let locale = Locale(identifier: language)
        #expect(state.statusText(now: now, bundle: try bundle(language), locale: locale) == text)
    }

    @Test(arguments: [("en", "2 hours", "30 minutes"), ("es", "2 horas", "30 minutos"), ("cs", "2 hodiny", "30 minut")])
    func RF05_RF16_durationsAreNamedInEachLanguage(language: String, hours: String, minutes: String) {
        let locale = Locale(identifier: language)
        #expect(ActivationDuration.twoHours.title(locale: locale) == hours)
        #expect(ActivationDuration.thirtyMinutes.title(locale: locale) == minutes)
    }

    @Test func RF06_RF16_withoutExpirationOrInactive() throws {
        let state = ActivationState.active(until: nil)
        #expect(state.statusText(now: now, bundle: try bundle("en")) == "Macchiato is active")
        #expect(state.statusText(now: now, bundle: try bundle("es")) == "Macchiato está activo")
        #expect(ActivationState.inactive.statusText(now: now) == nil)
    }

    @Test(arguments: [
        (1.0, CoffeeStrength.light), (900, .light), (901, .medium), (3_600, .medium), (3_601, .strong)
    ])
    func RF04_strengthFollowsTheRemainingTime(seconds: TimeInterval, strength: CoffeeStrength) {
        #expect(ActivationState.active(until: now + seconds).strength(now: now) == strength)
    }

    @Test func RF04_withoutExpirationIsTheStrongest() {
        #expect(ActivationState.active(until: nil).strength(now: now) == .extraStrong)
        #expect(ActivationState.inactive.strength(now: now) == nil)
    }

    @Test func RF14_eachDurationShowsItsStrength() {
        #expect(ActivationDuration.allCases.map(\.strength) == [
            .extraStrong, .strong, .strong, .medium, .medium, .light, .light, .light
        ])
    }

    @Test func RF05_offersTheDurationsFromLongestToShortest() {
        #expect(ActivationDuration.allCases.map(\.seconds) == [0, 18000, 7200, 3600, 1800, 900, 600, 300])
    }
}
