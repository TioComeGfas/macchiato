import AppKit

extension NSApplication {
    /// Standard About panel with a localized description followed by the license of Caffeine, which stays in English.
    @objc func showAboutPanel(_ sender: Any?) {
        let description = String(
            localized: "Prevents your Mac from going to sleep, dimming the screen or starting the screen saver.")
        let license = Bundle.main.url(forResource: "CaffeineLicense", withExtension: "txt")
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
        let credits = NSAttributedString(
            string: description + "\n\n" + license,
            attributes: [
                .font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize),
                .foregroundColor: NSColor.labelColor
            ]
        )
        // An empty build hides the parentheses that the panel adds after the version.
        orderFrontStandardAboutPanel(options: [
            .credits: credits, .applicationVersion: AppVersion.text(), .version: ""
        ])
    }
}
