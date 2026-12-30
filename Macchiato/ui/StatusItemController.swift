import AppKit

/// Cup in the menu bar. A click toggles; a right, ⌘ or ⌃ click opens the menu;
/// a fast double click opens the preferences.
final class StatusItemController: NSObject {
    private static let doubleClickInterval: TimeInterval = 0.2

    let statusItem = NSStatusBar.system.statusItem(withLength: 30)
    private let store: ActivationStore
    private let menu: StatusMenu
    private let onShowPreferences: () -> Void
    private var lastClick: TimeInterval = 0

    init(store: ActivationStore, onShowPreferences: @escaping () -> Void) {
        self.store = store
        self.onShowPreferences = onShowPreferences
        menu = StatusMenu(store: store, onShowPreferences: onShowPreferences)
        super.init()

        statusItem.button?.target = self
        statusItem.button?.action = #selector(clicked)
        statusItem.button?.sendAction(on: [.leftMouseUp, .rightMouseDown])
        update(store.state)
    }

    func update(_ state: ActivationState) {
        guard let button = statusItem.button else { return }
        button.image = NSImage(resource: state.isActive ? .cupActive : .cupInactive)
        button.toolTip = state.isActive
            ? String(localized: "Macchiato is ON.\nClick to allow your Mac to go to sleep.")
            : String(localized: "Macchiato is OFF.\nClick to prevent your Mac from going to sleep.")
        button.setAccessibilityLabel("Macchiato")
        button.setAccessibilityValue(state.isActive ? String(localized: "On") : String(localized: "Off"))
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        if let event, Self.opensMenu(event) {
            showMenu()
        } else {
            click(event)
        }
    }

    static func opensMenu(_ event: NSEvent) -> Bool {
        event.type == .rightMouseDown || !event.modifierFlags.isDisjoint(with: [.command, .control])
    }

    /// `event` is nil when the click comes from an assistive technology.
    func click(_ event: NSEvent?) {
        store.toggle()
        let time = event?.timestamp ?? 0
        if time - lastClick < Self.doubleClickInterval {
            onShowPreferences()
            lastClick = 0
        } else {
            lastClick = time
        }
    }

    /// The menu is attached only while open; otherwise it would also take the plain clicks.
    private func showMenu() {
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }
}
