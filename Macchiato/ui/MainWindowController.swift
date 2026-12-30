import AppKit
import SwiftUI

/// Main window. The app appears in the Dock only while the window is open.
final class MainWindowController: NSObject, NSWindowDelegate {
    private let activation: ActivationStore
    private let preferences: PreferencesStore
    private(set) lazy var window = makeWindow()

    init(activation: ActivationStore, preferences: PreferencesStore) {
        self.activation = activation
        self.preferences = preferences
        super.init()
    }

    func show() {
        preferences.refreshLoginItem()
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    /// The user may come back from approving the login item in System Settings.
    func windowDidBecomeKey(_ notification: Notification) {
        preferences.refreshLoginItem()
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable, .miniaturizable],
                              backing: .buffered, defer: false)
        window.title = "Macchiato"
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.contentViewController = NSHostingController(
            rootView: MainView(activation: activation, preferences: preferences))
        window.center()
        return window
    }
}
