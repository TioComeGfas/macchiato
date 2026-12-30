import Foundation
import Testing
@testable import Macchiato

struct LocalizationTests {
    /// Texts of a compiled language. Plurals are kept apart because their value is not a plain string.
    private func texts(_ language: String, _ type: String) throws -> [String: Any] {
        let url = try #require(Bundle.main.url(
            forResource: "Localizable", withExtension: type, subdirectory: nil, localization: language))
        return try #require(NSDictionary(contentsOf: url) as? [String: Any])
    }

    @Test(arguments: Bundle.main.localizations.filter { !["Base", "en"].contains($0) })
    func RF16_everyLanguageIsComplete(language: String) throws {
        let strings = try texts(language, "strings")
        #expect(Set(strings.keys) == Set(try texts("es", "strings").keys))
        #expect(Set(try texts(language, "stringsdict").keys) == Set(try texts("es", "stringsdict").keys))
        for (key, value) in strings {
            let text = try #require(value as? String)
            #expect(!text.isEmpty)
            #expect(text.components(separatedBy: "%@").count == key.components(separatedBy: "%@").count, "\(key)")
        }
    }
}
