import Foundation
import IOKit.pwr_mgt
import OSLog

struct PowerAssertionError: Error {
    let code: IOReturn
}

final class IOKitPowerAssertion: PowerAssertion {
    private static let reason = "Macchiato is active" as CFString

    private let logger = Logger(subsystem: "cl.tiocomegfas.app.macchiato", category: "power")
    private var displayAssertion: IOPMAssertionID?
    /// macOS reuses the assertion when it receives the previous identifier.
    private var activityAssertion = IOPMAssertionID(kIOPMNullAssertionID)

    func hold() throws {
        guard displayAssertion == nil else { return }
        var id = IOPMAssertionID(kIOPMNullAssertionID)
        let result = IOPMAssertionCreateWithName(
            kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn), Self.reason, &id)
        guard result == kIOReturnSuccess else { throw PowerAssertionError(code: result) }
        displayAssertion = id
    }

    func release() {
        if let displayAssertion { IOPMAssertionRelease(displayAssertion) }
        displayAssertion = nil
        if activityAssertion != IOPMAssertionID(kIOPMNullAssertionID) { IOPMAssertionRelease(activityAssertion) }
        activityAssertion = IOPMAssertionID(kIOPMNullAssertionID)
    }

    func declareUserActivity() {
        let result = IOPMAssertionDeclareUserActivity(Self.reason, kIOPMUserActiveLocal, &activityAssertion)
        if result != kIOReturnSuccess { logger.error("Could not declare user activity: \(result)") }
    }
}
