import AppKit
import OSLog

/// Replaces this process with a new one that takes over the activation.
struct AppRelauncher {
    private let logger = Logger(subsystem: "cl.tiocomegfas.app.macchiato", category: "relaunch")

    /// This process quits only once the new one has taken over, so the Mac stays awake all the time.
    /// If the new one fails, this one goes on.
    func relaunch(handingOver state: ActivationState) async {
        let handover = ActivationHandover()
        handover.save(state)
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        configuration.activates = false
        configuration.addsToRecentItems = false
        do {
            let successor = try await NSWorkspace.shared.openApplication(
                at: Bundle.main.bundleURL, configuration: configuration)
            guard successor.processIdentifier != ProcessInfo.processInfo.processIdentifier else { return }
            while handover.isPending {
                if successor.isTerminated { return }
                try await Task.sleep(for: .milliseconds(50))
            }
            NSApp.terminate(nil)
        } catch {
            logger.error("Could not relaunch: \(error)")
        }
    }
}
