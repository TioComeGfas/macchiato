import AppKit
import SwiftUI

final class PreferencesWindowController: NSObject, NSWindowDelegate {
    private let store: PreferencesStore
    private lazy var window = makeWindow()

    init(store: PreferencesStore) {
        self.store = store
        super.init()
    }

    /// The user may come back from approving the login item in System Settings.
    func windowDidBecomeKey(_ notification: Notification) {
        store.refreshLoginItem()
    }

    func show() {
        store.refreshLoginItem()
        NSApp.activate(ignoringOtherApps: true)
        if !window.isVisible { window.center() }
        window.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable, .miniaturizable],
                              backing: .buffered, defer: false)
        window.title = String(localized: "Welcome to Macchiato")
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.contentViewController = NSHostingController(rootView: PreferencesView(
            store: store,
            onClose: { [weak window] in window?.close() },
            onQuit: { NSApp.terminate(nil) }
        ))
        return window
    }
}
