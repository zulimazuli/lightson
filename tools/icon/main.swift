// Renders the LightsOn app icon into an .iconset folder (and an optional preview PNG).
// Usage: make-icon <out.iconset> [preview.png]
// Build: swiftc app/Sources/Eye.swift tools/icon/main.swift -o build/make-icon
import AppKit

func renderIcon(pixels: Int) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: pixels, height: pixels)

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    defer { NSGraphicsContext.restoreGraphicsState() }

    let s = CGFloat(pixels)
    // macOS icon grid: 824/1024 content square, centred.
    let inset = s * 100 / 1024
    let tile = NSRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let shape = NSBezierPath(roundedRect: tile, xRadius: tile.width * 0.225, yRadius: tile.width * 0.225)

    // Night sky: violet at the top fading to deep indigo.
    let sky = NSGradient(colors: [
        NSColor(srgbRed: 0.12, green: 0.11, blue: 0.29, alpha: 1), // #1E1B4B
        NSColor(srgbRed: 0.43, green: 0.34, blue: 0.81, alpha: 1), // #6E56CF
    ])!
    sky.draw(in: shape, angle: 90)

    // A few stars, top right.
    NSColor(white: 1, alpha: 0.85).setFill()
    for (x, y, r) in [(0.72, 0.80, 0.012), (0.80, 0.70, 0.008), (0.64, 0.86, 0.007)] as [(CGFloat, CGFloat, CGFloat)] {
        NSBezierPath(ovalIn: NSRect(x: s * x - s * r, y: s * y - s * r, width: 2 * s * r, height: 2 * s * r)).fill()
    }

    // The open eye, scaled from the 18-pt grid to ~62% of the tile, nudged down.
    let scale = tile.width * 0.62 / 14 // eye is 14 units wide
    let transform = AffineTransform(translationByX: -9, byY: -9)
    var place = AffineTransform(scaleByX: scale, byY: scale)
    place.append(AffineTransform(translationByX: s / 2, byY: s * 0.46))

    let outline = Eye.openOutline()
    outline.transform(using: transform)
    outline.transform(using: place)
    NSColor.white.setFill()
    outline.fill()

    let pupil = Eye.pupil()
    pupil.transform(using: transform)
    pupil.transform(using: place)
    NSColor(srgbRed: 0.98, green: 0.75, blue: 0.14, alpha: 1).setFill() // #FBBF24 amber
    pupil.fill()

    let core = NSBezierPath(ovalIn: NSRect(x: 9 - 1.1, y: 9 - 1.1, width: 2.2, height: 2.2))
    core.transform(using: transform)
    core.transform(using: place)
    NSColor(srgbRed: 0.12, green: 0.11, blue: 0.29, alpha: 1).setFill()
    core.fill()

    return rep
}

func writePNG(_ rep: NSBitmapImageRep, to path: String) {
    let data = rep.representation(using: .png, properties: [:])!
    try! data.write(to: URL(fileURLWithPath: path))
}

let args = CommandLine.arguments
guard args.count >= 2 else {
    FileHandle.standardError.write("usage: make-icon <out.iconset> [preview.png]\n".data(using: .utf8)!)
    exit(2)
}
let iconset = args[1]
try! FileManager.default.createDirectory(atPath: iconset, withIntermediateDirectories: true)

for base in [16, 32, 128, 256, 512] {
    writePNG(renderIcon(pixels: base), to: "\(iconset)/icon_\(base)x\(base).png")
    writePNG(renderIcon(pixels: base * 2), to: "\(iconset)/icon_\(base)x\(base)@2x.png")
}
if args.count >= 3 {
    writePNG(renderIcon(pixels: 512), to: args[2])
}
