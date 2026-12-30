import Foundation
import Testing
import XCUIAutomation

@MainActor
@Suite(.serialized)
struct MacchiatoUITests {
    let app = XCUIApplication()

    private var icon: XCUIElement { app.statusItems.firstMatch }
    private var preferences: XCUIElement { app.windows["Welcome to Macchiato"] }

    private func launch(showsPreferences: Bool) {
        app.launchArguments = ["-SuppressLaunchMessage", showsPreferences ? "NO" : "YES",
                               "-ActivateOnLaunch", "NO", "-DefaultDuration", "0"]
        app.launch()
    }

    private func attach(_ element: XCUIElement, name: String) {
        Attachment.record(element.screenshot().pngRepresentation, named: "\(name).png")
    }

    @Test func RF08_showsThePreferencesAtLaunch() {
        launch(showsPreferences: true)
        #expect(preferences.waitForExistence(timeout: 5))
        attach(preferences, name: "preferences")
        preferences.buttons["Close"].firstMatch.click()
        #expect(preferences.waitForNonExistence(timeout: 5))
    }

    @Test func RF01_RF04_RF05_iconTogglesAndOpensTheMenu() {
        launch(showsPreferences: false)
        #expect(icon.waitForExistence(timeout: 5))
        #expect(!preferences.exists)
        attach(icon, name: "inactive")
        icon.click()
        #expect(icon.value as? String == "On")
        attach(icon, name: "active")

        icon.rightClick()
        #expect(app.menuItems["Macchiato is active"].waitForExistence(timeout: 5))
        app.menuItems["Preferences…"].firstMatch.click()
        #expect(preferences.waitForExistence(timeout: 5))
        #expect(icon.value as? String == "On")

        icon.click()
        #expect(icon.value as? String == "Off")
    }
}
