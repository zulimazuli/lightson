import AppKit

/// The LightsOn mark: a four-pane window, lit (filled) while active, dark (outline) when paused.
/// Paths are drawn on an 18 x 18 grid, origin bottom-left.
enum Glyph {
    static let gridSize: CGFloat = 18
    static let lineWidth: CGFloat = 1.5
    static let window = NSRect(x: 2.5, y: 2.5, width: 13, height: 13)
    static let cornerRadius: CGFloat = 2.2

    /// Rounded window outline; `inset` keeps a stroked frame inside the grid.
    static func frame(inset: CGFloat = 0) -> NSBezierPath {
        NSBezierPath(roundedRect: window.insetBy(dx: inset, dy: inset),
                     xRadius: cornerRadius, yRadius: cornerRadius)
    }

    /// The cross that splits the window into four panes.
    static func mullions() -> NSBezierPath {
        let path = NSBezierPath()
        path.move(to: NSPoint(x: window.midX, y: window.minY))
        path.line(to: NSPoint(x: window.midX, y: window.maxY))
        path.move(to: NSPoint(x: window.minX, y: window.midY))
        path.line(to: NSPoint(x: window.maxX, y: window.midY))
        return path
    }

    /// Amber for the lit icon, picked per menu bar appearance so it keeps contrast:
    /// brighter on a dark bar, deeper on a light one.
    static func amber() -> NSColor {
        let dark = NSAppearance.currentDrawing().bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        return dark
            ? NSColor(srgbRed: 0.98, green: 0.75, blue: 0.14, alpha: 1)  // #FBBF24
            : NSColor(srgbRed: 0.85, green: 0.47, blue: 0.02, alpha: 1)  // #D97706
    }

    /// Menu bar image. By default a template, so macOS tints it white or black to match
    /// the bar. With `amber`, the lit window is drawn in amber instead.
    static func menuBarImage(lit: Bool, amber useAmber: Bool = false) -> NSImage {
        let tinted = lit && useAmber
        let size = NSSize(width: gridSize, height: gridSize)
        let image = NSImage(size: size, flipped: false) { _ in
            (tinted ? amber() : NSColor.black).set()
            if lit {
                // Solid window with the mullions cut out: four glowing panes.
                frame().fill()
                NSGraphicsContext.current?.compositingOperation = .clear
                let cross = mullions()
                cross.lineWidth = 1.7
                cross.stroke()
                NSGraphicsContext.current?.compositingOperation = .sourceOver
            } else {
                let outline = frame(inset: lineWidth / 2)
                outline.lineWidth = lineWidth
                outline.stroke()
                let cross = mullions()
                cross.lineWidth = lineWidth
                cross.stroke()
            }
            return true
        }
        image.isTemplate = !tinted
        image.accessibilityDescription = lit ? "LightsOn: on" : "LightsOn: off"
        return image
    }
}
