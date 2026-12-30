import AppKit

/// Menu of the status item.
final class StatusMenu: NSMenu, NSMenuDelegate {
    private let store: ActivationStore
    private let onShowPreferences: () -> Void
    private let statusTextItem = NSMenuItem()
    private let statusSeparator = NSMenuItem.separator()

    init(store: ActivationStore, onShowPreferences: @escaping () -> Void) {
        self.store = store
        self.onShowPreferences = onShowPreferences
        super.init(title: "Macchiato")
        autoenablesItems = false
        delegate = self

        statusTextItem.isEnabled = false
        items = [
            statusTextItem,
            statusSeparator,
            item(String(localized: "About Macchiato"), #selector(showAbout)),
            item(String(localized: "Preferences…"), #selector(showPreferences)),
            .separator(),
            activateForItem(),
            .separator(),
            item(String(localized: "Quit"), #selector(quit))
        ]
        menuNeedsUpdate(self)
    }

    @available(*, unavailable)
    required init(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    func menuNeedsUpdate(_ menu: NSMenu) {
        let text = store.state.statusText(now: Date())
        statusTextItem.title = text ?? ""
        statusTextItem.isHidden = text == nil
        statusSeparator.isHidden = text == nil
    }

    private func activateForItem() -> NSMenuItem {
        let title = String(localized: "Activate for")
        let submenu = NSMenu(title: title)
        submenu.items = ActivationDuration.allCases.map { duration in
            let entry = item(duration.title, #selector(activate(_:)))
            entry.tag = duration.rawValue
            return entry
        }
        let parent = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        parent.submenu = submenu
        return parent
    }

    private func item(_ title: String, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    @objc private func activate(_ sender: NSMenuItem) {
        guard let duration = ActivationDuration(rawValue: sender.tag) else { return }
        store.activate(seconds: duration.seconds)
    }

    @objc private func showAbout() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc private func showPreferences() { onShowPreferences() }

    @objc private func quit() { NSApp.terminate(nil) }
}
