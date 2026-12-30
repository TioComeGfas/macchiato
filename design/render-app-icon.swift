// Regenerates the app icon PNGs from design/AppIcon.svg. Run from the repository root:
// swift design/render-app-icon.swift
import AppKit

let folder = "Macchiato/Assets.xcassets/AppIcon.appiconset"
guard let icon = NSImage(contentsOfFile: "design/AppIcon.svg") else { fatalError("design/AppIcon.svg not found") }

for size in [16, 32, 64, 128, 256, 512, 1024] {
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    ) else { fatalError("Could not create the \(size) px bitmap") }
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    NSGraphicsContext.current?.imageInterpolation = .high
    icon.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
    guard let png = bitmap.representation(using: .png, properties: [:]) else { fatalError("Could not encode PNG") }
    try png.write(to: URL(filePath: "\(folder)/icon_\(size).png"))
}
