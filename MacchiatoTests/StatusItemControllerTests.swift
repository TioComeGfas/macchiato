import AppKit
import Testing
@testable import Macchiato

@MainActor
struct StatusItemControllerTests {
    let store = ActivationStore(power: FakePowerAssertion(), session: FakeUserSession(), preferences: FakePreferences(),
                                notifier: FakeNotifier(), scheduler: FakeScheduler())

    private func event(_ type: NSEvent.EventType, at time: TimeInterval = 0,
                       flags: NSEvent.ModifierFlags = []) throws -> NSEvent {
        try #require(NSEvent.mouseEvent(with: type, location: .zero, modifierFlags: flags, timestamp: time,
                                        windowNumber: 0, context: nil, eventNumber: 0, clickCount: 1, pressure: 0))
    }

    @Test func RF01_RF04_clickTogglesTheCup() throws {
        let controller = StatusItemController(store: store, onShowPreferences: {})
        store.onStateChange = { [weak controller] in controller?.update($0) }
        let button = try #require(controller.statusItem.button)
        let emptyCup = try #require(button.image)
        #expect(emptyCup.isTemplate)

        controller.click(try event(.leftMouseUp, at: 10))
        let fullCup = try #require(button.image)
        #expect(store.state.isActive)
        #expect(fullCup.isTemplate)
        #expect(fullCup.tiffRepresentation == NSImage(resource: .cupActive).tiffRepresentation)
        #expect(fullCup.tiffRepresentation != emptyCup.tiffRepresentation)

        controller.click(nil)
        #expect(!store.state.isActive)
        #expect(button.image?.tiffRepresentation == emptyCup.tiffRepresentation)
    }

    @Test func RF05_rightCommandAndControlClicksOpenTheMenu() throws {
        #expect(StatusItemController.opensMenu(try event(.rightMouseDown)))
        #expect(StatusItemController.opensMenu(try event(.leftMouseUp, flags: .command)))
        #expect(StatusItemController.opensMenu(try event(.leftMouseUp, flags: .control)))
        #expect(!StatusItemController.opensMenu(try event(.leftMouseUp)))
        #expect(!StatusItemController.opensMenu(try event(.leftMouseUp, flags: .shift)))
    }

    @Test func RF09_fastDoubleClickOpensThePreferences() throws {
        var opened = 0
        let controller = StatusItemController(store: store, onShowPreferences: { opened += 1 })
        controller.click(try event(.leftMouseUp, at: 10))
        controller.click(try event(.leftMouseUp, at: 10.5))
        #expect(opened == 0)
        controller.click(try event(.leftMouseUp, at: 10.6))
        #expect(opened == 1)
    }

    @Test func RF09_reopeningTheAppShowsThePreferences() throws {
        let delegate = try #require(NSApp.delegate as? AppDelegate)
        #expect(!delegate.applicationShouldHandleReopen(NSApp, hasVisibleWindows: false))
        #expect(NSApp.windows.contains { $0.title == "Welcome to Macchiato" && $0.isVisible })
    }
}
