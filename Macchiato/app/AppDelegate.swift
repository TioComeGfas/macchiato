import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    let activation: ActivationStore
    private let preferences: Preferences
    private let scheduler = TimerTaskScheduler()
    /// Created with the window: most of the time the app is only in the menu bar.
    private lazy var mainWindow = makeMainWindow()
    private lazy var memoryReclaimer = MemoryReclaimer(
        scheduler: scheduler,
        isBusy: {
            RunLoop.main.currentMode == .eventTracking
                || NSApp.windows.contains { $0.isVisible && $0.styleMask.contains(.titled) }
        },
        relaunch: { [activation] in
            Task { await AppRelauncher().relaunch(handingOver: activation.state) }
        }
    )
    private var statusItem: StatusItemController?

    override init() {
        preferences = UserDefaultsPreferences()
        activation = ActivationStore(
            power: IOKitPowerAssertion(),
            session: WorkspaceUserSession(),
            preferences: preferences,
            notifier: DistributedActivationNotifier(),
            scheduler: scheduler
        )
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let statusItem = StatusItemController(store: activation, onOpenWindow: { [weak self] in
            self?.openWindow()
        })
        self.statusItem = statusItem
        activation.onStateChange = { [weak statusItem] in statusItem?.update($0) }

        if ActivationHandover().takeOver(restore: activation.restore) { return }
        if preferences.showsWindowAtLaunch { openWindow() }
        activation.start()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        openWindow()
        return false
    }

    private func openWindow() { mainWindow.show() }

    private func makeMainWindow() -> MainWindowController {
        NSApp.mainMenu = MainMenu.make()
        let controller = MainWindowController(
            activation: activation,
            preferences: PreferencesStore(preferences: preferences, loginItem: MainAppLoginItem())
        )
        controller.onVisibilityChange = { [weak self] in self?.memoryReclaimer.windowVisibilityChanged($0) }
        return controller
    }

    // MARK: AppleScript property `active`

    func application(_ sender: NSApplication, delegateHandlesKey key: String) -> Bool {
        key == "isMacchiatoActive"
    }

    @objc var isMacchiatoActive: Bool { activation.state.isActive }
}
