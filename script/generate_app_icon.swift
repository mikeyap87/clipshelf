import AppKit
import Foundation

let outputURL = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? ".build/AppIcon.iconset")
try? FileManager.default.removeItem(at: outputURL)
try FileManager.default.createDirectory(at: outputURL, withIntermediateDirectories: true)

let sizes: [(String, CGFloat)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (filename, size) in sizes {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()

    let rect = NSRect(x: 0, y: 0, width: size, height: size)
    NSColor.clear.setFill()
    rect.fill()

    let inset = size * 0.08
    let appRect = rect.insetBy(dx: inset, dy: inset)
    let radius = size * 0.22
    let background = NSBezierPath(roundedRect: appRect, xRadius: radius, yRadius: radius)
    NSColor(red: 0.09, green: 0.10, blue: 0.13, alpha: 1).setFill()
    background.fill()

    let pageRect = NSRect(
        x: size * 0.28,
        y: size * 0.22,
        width: size * 0.44,
        height: size * 0.56
    )
    NSColor(red: 0.97, green: 0.95, blue: 0.90, alpha: 1).setFill()
    NSBezierPath(roundedRect: pageRect, xRadius: size * 0.08, yRadius: size * 0.08).fill()

    let clipRect = NSRect(
        x: size * 0.38,
        y: size * 0.74,
        width: size * 0.24,
        height: size * 0.12
    )
    NSColor(red: 0.86, green: 0.72, blue: 0.40, alpha: 1).setFill()
    NSBezierPath(roundedRect: clipRect, xRadius: size * 0.055, yRadius: size * 0.055).fill()

    let bolt = NSBezierPath()
    bolt.move(to: NSPoint(x: size * 0.54, y: size * 0.66))
    bolt.line(to: NSPoint(x: size * 0.35, y: size * 0.42))
    bolt.line(to: NSPoint(x: size * 0.49, y: size * 0.42))
    bolt.line(to: NSPoint(x: size * 0.43, y: size * 0.22))
    bolt.line(to: NSPoint(x: size * 0.66, y: size * 0.50))
    bolt.line(to: NSPoint(x: size * 0.51, y: size * 0.50))
    bolt.close()
    NSColor(red: 0.94, green: 0.36, blue: 0.23, alpha: 1).setFill()
    bolt.fill()

    image.unlockFocus()

    guard
        let tiff = image.tiffRepresentation,
        let bitmap = NSBitmapImageRep(data: tiff),
        let png = bitmap.representation(using: .png, properties: [:])
    else {
        continue
    }
    try png.write(to: outputURL.appendingPathComponent(filename), options: [.atomic])
}
