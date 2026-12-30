import AppKit

/// Macchiato.sdef refers to these classes by name.
@objc(TurnOnScriptCommand)
final class TurnOnScriptCommand: NSScriptCommand {
    nonisolated override func performDefaultImplementation() -> Any? {
        let seconds = evaluatedArguments?["duration"] as? Int ?? 0
        MainActor.assumeIsolated {
            (NSApp.delegate as? AppDelegate)?.activation.activate(seconds: TimeInterval(seconds))
        }
        return nil
    }
}

@objc(TurnOffScriptCommand)
final class TurnOffScriptCommand: NSScriptCommand {
    nonisolated override func performDefaultImplementation() -> Any? {
        MainActor.assumeIsolated {
            (NSApp.delegate as? AppDelegate)?.activation.deactivate()
        }
        return nil
    }
}
