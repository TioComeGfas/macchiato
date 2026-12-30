import AppKit
import IOKit.pwr_mgt
import Testing
@testable import Macchiato

/// Runs inside the sandboxed app, against the real delegate, macOS assertions and AppleScript.
@MainActor
@Suite(.serialized)
struct SystemIntegrationTests {
    /// The host app starts active if the user configured it that way.
    init() throws {
        try #require(NSApp.delegate as? AppDelegate).activation.deactivate()
    }

    private var heldAssertions: [String] {
        var result: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsByProcess(&result) == kIOReturnSuccess,
              let all = result?.takeRetainedValue() as? [NSNumber: [[String: Any]]],
              let own = all[NSNumber(value: ProcessInfo.processInfo.processIdentifier)] else { return [] }
        return own.filter { $0[kIOPMAssertionNameKey] as? String == "Macchiato is active" }
            .compactMap { $0[kIOPMAssertionTypeKey] as? String }
    }

    private func run(_ command: String) throws -> NSAppleEventDescriptor {
        let script = try #require(NSAppleScript(source: """
            tell application id "cl.tiocomegfas.app.macchiato" to \(command)
            """))
        var error: NSDictionary?
        let result = script.executeAndReturnError(&error)
        #expect(error == nil)
        return result
    }

    @Test func RF02_macOSRegistersAndReleasesTheAssertions() throws {
        let power = IOKitPowerAssertion()
        try power.hold()
        try power.hold()
        power.declareUserActivity()
        power.declareUserActivity()
        #expect(heldAssertions.count { $0 == kIOPMAssertionTypePreventUserIdleDisplaySleep } == 1)
        #expect(heldAssertions.count == 2)
        power.release()
        #expect(heldAssertions.isEmpty)
    }

    @Test func RF10_followsTheMacOSSessionNotifications() {
        let session = WorkspaceUserSession()
        var changes = 0
        session.onChange = { changes += 1 }
        let center = NSWorkspace.shared.notificationCenter
        center.post(name: NSWorkspace.sessionDidResignActiveNotification, object: nil)
        #expect(!session.isInForeground)
        center.post(name: NSWorkspace.sessionDidBecomeActiveNotification, object: nil)
        #expect(session.isInForeground)
        #expect(changes == 2)
    }

    @Test func RF10_knowsTheSessionFromTheStart() {
        #expect(WorkspaceUserSession.isOnConsole([kCGSessionOnConsoleKey: true]))
        #expect(!WorkspaceUserSession.isOnConsole([kCGSessionOnConsoleKey: false]))
        #expect(WorkspaceUserSession().isInForeground)
    }

    @Test func RF11_appleScriptControlsTheApp() async throws {
        #expect(try !run("get active").booleanValue)
        _ = try run("turn on")
        #expect(try run("get active").booleanValue)
        #expect(!heldAssertions.isEmpty)
        _ = try run("turn off")
        #expect(try !run("get active").booleanValue)
        #expect(heldAssertions.isEmpty)

        _ = try run("turn on for 1")
        #expect(try run("get active").booleanValue)
        let deadline = Date() + 10
        while try run("get active").booleanValue, Date() < deadline {
            try await Task.sleep(for: .milliseconds(200))
        }
        #expect(try !run("get active").booleanValue)
    }

    @Test func RF12_publishesDistributedNotifications() async throws {
        let recorder = NotificationRecorder()
        let notifier = DistributedActivationNotifier()
        notifier.activated(seconds: 300)
        notifier.activated(seconds: nil)
        notifier.deactivated()
        try await Task.sleep(for: .seconds(1))
        #expect(recorder.events == ["activation 300", "activation -1", "deactivation "])
    }
}

@MainActor
private final class NotificationRecorder: NSObject {
    private static let prefix = "cl.tiocomegfas.app.macchiato."
    var events: [String] = []

    override init() {
        super.init()
        for name in ["activation", "deactivation"] {
            DistributedNotificationCenter.default().addObserver(
                self, selector: #selector(received), name: Notification.Name(Self.prefix + name),
                object: nil, suspensionBehavior: .deliverImmediately)
        }
    }

    @objc private func received(_ notification: Notification) {
        let name = notification.name.rawValue.dropFirst(Self.prefix.count)
        events.append("\(name) \(notification.object as? String ?? "")")
    }
}
