import AppKit
import Testing
@testable import Macchiato

@MainActor
struct AboutPanelTests {
    @Test func showsTheLicenseOfCaffeine() throws {
        let previous = Set(NSApp.windows)
        NSApp.showAboutPanel(nil)
        let panel = try #require(NSApp.windows.first { !previous.contains($0) && $0.isVisible })
        defer { panel.close() }
        let credits = try #require(textView(in: panel.contentView)).string
        #expect(credits.contains("Copyright (c) 2006-2018 Tomas Franzén, Lighthead Software"))
        #expect(credits.contains("Permission is hereby granted"))
    }

    private func textView(in view: NSView?) -> NSTextView? {
        guard let view else { return nil }
        return view as? NSTextView ?? view.subviews.lazy.compactMap { textView(in: $0) }.first
    }
}
