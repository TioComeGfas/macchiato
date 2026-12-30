import Foundation

final class TimerTaskScheduler: TaskScheduler {
    private struct TimerTask: ScheduledTask {
        let timer: Timer
        func cancel() { timer.invalidate() }
    }

    func schedule(after interval: TimeInterval, repeats: Bool, action: @escaping () -> Void) -> ScheduledTask {
        let timer = Timer(timeInterval: interval, repeats: repeats) { _ in
            MainActor.assumeIsolated { action() }
        }
        // Lets macOS group the wake-ups of the processor.
        if repeats { timer.tolerance = interval / 10 }
        // Common modes: it must also fire while the menu is open.
        RunLoop.main.add(timer, forMode: .common)
        return TimerTask(timer: timer)
    }
}
