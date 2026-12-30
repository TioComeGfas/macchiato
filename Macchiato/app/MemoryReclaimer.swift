import Foundation

/// macOS never gives back what a process loads to draw a window, about 20 MB. A while after the
/// window is closed, the app is replaced by a new process that has not drawn any.
final class MemoryReclaimer {
    static let delay: TimeInterval = 5

    private let scheduler: TaskScheduler
    private let isBusy: () -> Bool
    private let relaunch: () -> Void
    private var pending: ScheduledTask?

    init(scheduler: TaskScheduler, isBusy: @escaping () -> Bool, relaunch: @escaping () -> Void) {
        self.scheduler = scheduler
        self.isBusy = isBusy
        self.relaunch = relaunch
    }

    func windowVisibilityChanged(_ isVisible: Bool) {
        pending?.cancel()
        pending = nil
        if !isVisible { retry() }
    }

    func retry() {
        pending?.cancel()
        pending = scheduler.schedule(after: Self.delay, repeats: false) { [weak self] in self?.reclaim() }
    }

    private func reclaim() {
        if isBusy() { retry() } else { relaunch() }
    }
}
