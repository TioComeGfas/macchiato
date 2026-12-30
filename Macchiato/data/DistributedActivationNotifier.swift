import Foundation

final class DistributedActivationNotifier: ActivationNotifier {
    private static let activation = Notification.Name("cl.tiocomegfas.app.macchiato.activation")
    private static let deactivation = Notification.Name("cl.tiocomegfas.app.macchiato.deactivation")

    /// The sandbox forbids `userInfo`, so the seconds travel as the object: "-1" when it never expires.
    func activated(seconds: TimeInterval?) {
        post(Self.activation, object: String(Int(seconds ?? -1)))
    }

    func deactivated() {
        post(Self.deactivation, object: nil)
    }

    private func post(_ name: Notification.Name, object: String?) {
        DistributedNotificationCenter.default()
            .postNotificationName(name, object: object, userInfo: nil, deliverImmediately: true)
    }
}
