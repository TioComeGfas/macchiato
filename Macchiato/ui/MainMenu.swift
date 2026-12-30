import AppKit

/// Menu bar of the app, visible while its window is open.
enum MainMenu {
    static func make() -> NSMenu {
        let appMenu = NSMenu()
        let menu = NSMenu()
        let appItem = NSMenuItem()

        appMenu.addItem(
            withTitle: String(localized: "About Macchiato"),
            action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)),
            keyEquivalent: ""
        )
        appMenu.addItem(.separator())

        appMenu.addItem(
            withTitle: String(localized: "Close Window"),
            action: #selector(NSWindow.performClose(_:)),
            keyEquivalent: "w"
        )

        appMenu.addItem(
            withTitle: String(localized: "Quit Macchiato"),
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )

        appItem.submenu = appMenu
        menu.addItem(appItem)
        return menu
    }
}
