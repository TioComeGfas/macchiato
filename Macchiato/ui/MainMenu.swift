import AppKit

/// Never visible, because the app has no Dock icon, but it provides the shortcuts of its windows.
enum MainMenu {
    static func make(preferencesTarget: AnyObject, preferencesAction: Selector) -> NSMenu {
        let appMenu = NSMenu()
        let preferences = appMenu.addItem(withTitle: String(localized: "Preferences…"),
                                          action: preferencesAction, keyEquivalent: ",")
        preferences.target = preferencesTarget
        appMenu.addItem(withTitle: String(localized: "Close"),
                        action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        appMenu.addItem(withTitle: String(localized: "Quit"),
                        action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")

        let menu = NSMenu()
        let appItem = NSMenuItem()
        appItem.submenu = appMenu
        menu.addItem(appItem)
        return menu
    }
}
