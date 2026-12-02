// Renders the LightsOn app icon into an .iconset folder (and an optional preview PNG).
// Usage: make-icon <out.iconset> [preview.png]
// Build: swiftc app/Sources/Glyph.swift tools/icon/main.swift -o build/make-icon
//
// Design: a warm, lit four-pane window glowing in a night sky, with a crescent moon
// and a few stars. The window is the same shape as the menu bar glyph.
import AppKit

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255,
            green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255,
            alpha: alpha)
}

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
    shape.addClip()

    // Night sky.
    let night = NSGradient(colors: [color(0x0B1026), color(0x24306B)])!
    night.draw(in: tile, angle: 90)

    // Crescent moon, top left: a disc with an offset bite punched out. The layer keeps
    // the punch-out from touching the sky underneath.
    let moonRect = NSRect(x: tile.minX + tile.width * 0.14, y: tile.minY + tile.height * 0.72,
                          width: tile.width * 0.13, height: tile.width * 0.13)
    let context = NSGraphicsContext.current!
    context.cgContext.beginTransparencyLayer(auxiliaryInfo: nil)
    color(0xE2E8F0).setFill()
    NSBezierPath(ovalIn: moonRect).fill()
    context.compositingOperation = .destinationOut
    NSBezierPath(ovalIn: moonRect.offsetBy(dx: moonRect.width * 0.35, dy: moonRect.width * 0.18)).fill()
    context.compositingOperation = .sourceOver
    context.cgContext.endTransparencyLayer()

    // Stars, top right. Skipped at tiny sizes where they turn to noise.
    if pixels >= 64 {
        color(0xFFFFFF, 0.8).setFill()
        for (x, y, r) in [(0.78, 0.82, 0.010), (0.86, 0.68, 0.007), (0.66, 0.88, 0.006)] as [(CGFloat, CGFloat, CGFloat)] {
            let d = tile.width * r * 2
            NSBezierPath(ovalIn: NSRect(x: tile.minX + tile.width * x, y: tile.minY + tile.height * y,
                                        width: d, height: d)).fill()
        }
    }

    // Warm glow behind the window.
    let center = NSPoint(x: tile.midX, y: tile.minY + tile.height * 0.44)
    NSGradient(colors: [color(0xFCD34D, 0.6), color(0xF59E0B, 0.18), color(0xF59E0B, 0)],
               atLocations: [0, 0.45, 1], colorSpace: .sRGB)!
        .draw(fromCenter: center, radius: 0, toCenter: center, radius: tile.width * 0.42, options: [])

    // The lit window: the 18-pt glyph scaled to 56% of the tile.
    let place = NSAffineTransform()
    place.translateX(by: center.x, yBy: center.y)
    place.scale(by: tile.width * 0.56 / Glyph.gridSize)
    place.translateX(by: -Glyph.gridSize / 2, yBy: -Glyph.gridSize / 2)
    place.concat()

    let frame = Glyph.frame()
    NSGradient(colors: [color(0xF59E0B), color(0xFDE68A)])!.draw(in: frame, angle: 90)
    color(0x1B2350).setStroke()
    let mullions = Glyph.mullions()
    mullions.lineWidth = 1.2
    mullions.stroke()
    frame.lineWidth = 1.2
    frame.stroke()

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
