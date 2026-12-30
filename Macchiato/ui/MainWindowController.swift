import AppKit
import SwiftUI

/// Main window. The app appears in the Dock only while the window is open.
final class MainWindowController: NSObject, NSWindowDelegate {
    private let activation: ActivationStore
    private let preferences: PreferencesStore
    private(set) lazy var window = makeWindow()
    var onVisibilityChange: ((Bool) -> Void)?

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
        onVisibilityChange?(true)
    }

    /// The user may come back from approving the login item in System Settings.
    func windowDidBecomeKey(_ notification: Notification) {
        preferences.refreshLoginItem()
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        onVisibilityChange?(false)
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(
            contentRect: .zero,
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Macchiato"
        window.isReleasedWhenClosed = false
        window.delegate = self
        // The pane shows its own title, as in System Settings.
        window.titleVisibility = .hidden
        window.toolbarStyle = .unified
        let content = NSHostingController(rootView: MainView(activation: activation, preferences: preferences))
        content.sceneBridgingOptions = .toolbars
        window.contentViewController = content
        window.setContentSize(NSSize(width: 740, height: 680))
        window.center()
        return window
    }
}
