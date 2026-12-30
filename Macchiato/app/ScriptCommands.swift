import AppKit

/// AppleScript `turn on [for seconds]`. The class names are the ones in Macchiato.sdef.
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

/// AppleScript `turn off`.
@objc(TurnOffScriptCommand)
final class TurnOffScriptCommand: NSScriptCommand {
    nonisolated override func performDefaultImplementation() -> Any? {
        MainActor.assumeIsolated {
            (NSApp.delegate as? AppDelegate)?.activation.deactivate()
        }
        return nil
    }
}
