import AppKit

@main
enum MacchiatoApp {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        // NSApplication does not retain its delegate.
        withExtendedLifetime(delegate) { app.run() }
    }
}
