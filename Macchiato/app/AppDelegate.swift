import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    let activation: ActivationStore
    private let preferences: Preferences
    private let mainWindow: MainWindowController
    private var statusItem: StatusItemController?

    override init() {
        preferences = UserDefaultsPreferences()
        activation = ActivationStore(
            power: IOKitPowerAssertion(),
            session: WorkspaceUserSession(),
            preferences: preferences,
            notifier: DistributedActivationNotifier(),
            scheduler: TimerTaskScheduler()
        )
        mainWindow = MainWindowController(
            activation: activation,
            preferences: PreferencesStore(preferences: preferences, loginItem: MainAppLoginItem())
        )
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MainMenu.make()
        let statusItem = StatusItemController(store: activation, onOpenWindow: { [weak self] in
            self?.openWindow()
        })
        self.statusItem = statusItem
        activation.onStateChange = { [weak statusItem] in statusItem?.update($0) }

        if preferences.showsWindowAtLaunch { openWindow() }
        activation.start()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        openWindow()
        return false
    }

    private func openWindow() { mainWindow.show() }

    // MARK: AppleScript property `active`

    func application(_ sender: NSApplication, delegateHandlesKey key: String) -> Bool {
        key == "isMacchiatoActive"
    }

    @objc var isMacchiatoActive: Bool { activation.state.isActive }
}
