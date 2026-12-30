import Foundation
import Testing
import XCUIAutomation

@MainActor
@Suite(.serialized)
struct MacchiatoUITests {
    let app = XCUIApplication()

    private var icon: XCUIElement { app.statusItems.firstMatch }
    private var window: XCUIElement { app.windows["Macchiato"] }

    private func launch(showsWindow: Bool) {
        app.launchArguments = ["-SuppressLaunchMessage", showsWindow ? "NO" : "YES",
                               "-ActivateOnLaunch", "NO", "-DefaultDuration", "0",
                               "-AppleLanguages", "(en)"]
        app.launch()
    }

    private func attach(_ element: XCUIElement, name: String) {
        Attachment.record(element.screenshot().pngRepresentation, named: "\(name).png")
    }

    @Test func RF08_RF14_theWindowOpensAtLaunchAndToggles() {
        launch(showsWindow: true)
        #expect(window.waitForExistence(timeout: 5))
        attach(window, name: "window")
        window.buttons["Turn On"].click()
        #expect(window.buttons["Turn Off"].waitForExistence(timeout: 5))
        #expect(icon.value as? String == "On")
    }

    @Test func RF01_RF04_RF05_iconTogglesAndOpensTheMenu() {
        launch(showsWindow: false)
        #expect(icon.waitForExistence(timeout: 5))
        #expect(!window.exists)
        attach(icon, name: "inactive")
        icon.click()
        #expect(icon.value as? String == "On")
        attach(icon, name: "active")

        icon.rightClick()
        #expect(app.menuItems["Macchiato is active"].waitForExistence(timeout: 5))
        app.menuItems["Open Macchiato"].firstMatch.click()
        #expect(window.waitForExistence(timeout: 5))
        #expect(icon.value as? String == "On")

        icon.click()
        #expect(icon.value as? String == "Off")
    }
}
