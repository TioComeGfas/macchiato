import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    let activation: ActivationStore
    private let preferences: Preferences
    private let scheduler = TimerTaskScheduler()
    private let session = WorkspaceUserSession()
    /// Created with the window: most of the time the app is only in the menu bar.
    private lazy var mainWindow = makeMainWindow()
    private lazy var memoryReclaimer = MemoryReclaimer(
        scheduler: scheduler,
        isBusy: { [weak self] in self?.isBusy ?? true },
        relaunch: { [weak self] in self?.relaunch() }
    )
    private var statusItem: StatusItemController?

    override init() {
        preferences = UserDefaultsPreferences()
        activation = ActivationStore(
            power: IOKitPowerAssertion(),
            session: session,
            preferences: preferences,
            notifier: DistributedActivationNotifier(),
            scheduler: scheduler
        )
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let handover = ActivationHandover()
        guard handover.isOffered else {
            start()
            return
        }
        Task {
            switch await handover.accept(restore: activation.restore) {
            case .accepted: showStatusItem()
            case .rejected: NSApp.terminate(nil)
            case .notOffered: start()
            }
        }
    }

    private func start() {
        showStatusItem()
        if preferences.showsWindowAtLaunch { openWindow() }
        activation.start()
    }

    private func showStatusItem() {
        let statusItem = StatusItemController(store: activation, onOpenWindow: { [weak self] in
            self?.openWindow()
        })
        self.statusItem = statusItem
        activation.onStateChange = { [weak statusItem] in statusItem?.update($0) }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        openWindow()
        return false
    }

    private func openWindow() { mainWindow.show() }

    /// True while replacing the process would interrupt the user, or would start it in the background session.
    private var isBusy: Bool {
        !session.isInForeground
            || RunLoop.main.currentMode == .eventTracking
            || NSApp.windows.contains { $0.isVisible && $0.styleMask.contains(.titled) }
    }

    private func relaunch() {
        let state = activation.state
        Task {
            await AppRelauncher().relaunch(handingOver: state) { !isBusy && activation.state == state }
            memoryReclaimer.retry()
        }
    }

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
