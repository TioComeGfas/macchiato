import AppKit
import OSLog

/// Replaces this process with a new one that takes over the activation.
struct AppRelauncher {
    private let logger = Logger(subsystem: "cl.tiocomegfas.app.macchiato", category: "relaunch")

    /// This process quits only once the new one keeps the Mac awake, and only if `canLeave` is still true.
    /// Otherwise the new one quits. Returns only in that case.
    func relaunch(handingOver state: ActivationState, canLeave: () -> Bool) async {
        do {
            let isReplaced = try await ActivationHandover().offer(state, canLeave: canLeave) {
                let configuration = NSWorkspace.OpenConfiguration()
                configuration.createsNewApplicationInstance = true
                configuration.activates = false
                configuration.addsToRecentItems = false
                let successor = try await NSWorkspace.shared.openApplication(
                    at: Bundle.main.bundleURL, configuration: configuration)
                return { !successor.isTerminated }
            }
            if isReplaced { NSApp.terminate(nil) }
        } catch {
            logger.error("Could not relaunch: \(error)")
        }
    }
}
