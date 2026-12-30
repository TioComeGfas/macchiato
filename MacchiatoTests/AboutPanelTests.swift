import AppKit
import Testing
@testable import Macchiato

@MainActor
struct AboutPanelTests {
    @Test func showsTheLicenseWithAllTheAuthors() throws {
        let previous = Set(NSApp.windows)
        NSApp.showAboutPanel(nil)
        let panel = try #require(NSApp.windows.first { !previous.contains($0) && $0.isVisible })
        defer { panel.close() }
        let credits = try #require(textView(in: panel.contentView)).string
        #expect(credits.contains("Copyright (c) 2026 Fredy Moncada"))
        #expect(credits.contains("Copyright (c) 2018 Michael Jones, IntelliScape Computer Solutions"))
        #expect(credits.contains("Copyright (c) 2006-2018 Tomas Franzén, Lighthead Software"))
        #expect(credits.contains("Permission is hereby granted"))
    }

    @Test func showsTheFullVersion() throws {
        let previous = Set(NSApp.windows)
        NSApp.showAboutPanel(nil)
        let panel = try #require(NSApp.windows.first { !previous.contains($0) && $0.isVisible })
        defer { panel.close() }
        let labels = labels(in: panel.contentView)
        #expect(labels.contains { $0.hasSuffix(AppVersion.text()) }, "\(labels)")
    }

    private func labels(in view: NSView?) -> [String] {
        guard let view else { return [] }
        return ((view as? NSTextField).map { [$0.stringValue] } ?? []) + view.subviews.flatMap { labels(in: $0) }
    }

    private func textView(in view: NSView?) -> NSTextView? {
        guard let view else { return nil }
        return view as? NSTextView ?? view.subviews.lazy.compactMap { textView(in: $0) }.first
    }
}
