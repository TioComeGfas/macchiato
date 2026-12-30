import Testing
@testable import Macchiato

struct AppVersionTests {
    @Test func joinsTheVersionAndTheBuild() {
        #expect(AppVersion.text(info: ["CFBundleShortVersionString": "2.3.4", "CFBundleVersion": "56"]) == "2.3.4.56")
    }

    @Test func theAppHasFourNumbers() {
        #expect(AppVersion.text().wholeMatch(of: /\d+\.\d+\.\d+\.\d+/) != nil)
    }
}
