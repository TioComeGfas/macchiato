import AppKit

/// Quick actions of the status item; everything else is in the window.
final class StatusMenu: NSMenu, NSMenuDelegate {
    private let store: ActivationStore
    private let onOpenWindow: () -> Void
    private let statusTextItem = NSMenuItem()
    private let statusSeparator = NSMenuItem.separator()

    init(store: ActivationStore, onOpenWindow: @escaping () -> Void) {
        self.store = store
        self.onOpenWindow = onOpenWindow
        super.init(title: "Macchiato")
        autoenablesItems = false
        delegate = self

        statusTextItem.isEnabled = false
        items = [
            statusTextItem,
            statusSeparator,
            activateForItem(),
            item(String(localized: "Open Macchiato"), #selector(openWindow)),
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

    @objc private func openWindow() { onOpenWindow() }

    @objc private func quit() { NSApp.terminate(nil) }
}
