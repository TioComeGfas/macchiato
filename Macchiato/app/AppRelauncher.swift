import AppKit
import OSLog

struct AppRelauncher {
    private let logger = Logger(subsystem: "cl.tiocomegfas.app.macchiato", category: "relaunch")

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
