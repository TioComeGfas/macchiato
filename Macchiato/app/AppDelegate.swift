import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    let activation: ActivationStore
    private let preferences: Preferences
    private let preferencesWindow: PreferencesWindowController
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
        preferencesWindow = PreferencesWindowController(
            store: PreferencesStore(preferences: preferences, loginItem: MainAppLoginItem())
        )
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MainMenu.make(preferencesTarget: self, preferencesAction: #selector(showPreferences))
        let statusItem = StatusItemController(store: activation, onShowPreferences: { [weak self] in
            self?.showPreferences()
        })
        self.statusItem = statusItem
        activation.onStateChange = { [weak statusItem] in statusItem?.update($0) }

        if preferences.showsPreferencesAtLaunch { showPreferences() }
        activation.start()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showPreferences()
        return false
    }

    @objc private func showPreferences() { preferencesWindow.show() }

    // MARK: AppleScript property `active`

    func application(_ sender: NSApplication, delegateHandlesKey key: String) -> Bool {
        key == "isMacchiatoActive"
    }

    @objc var isMacchiatoActive: Bool { activation.state.isActive }
}
