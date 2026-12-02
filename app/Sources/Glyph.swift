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

    /// Template image for the menu bar; macOS tints it for light/dark mode.
    static func menuBarImage(lit: Bool) -> NSImage {
        let size = NSSize(width: gridSize, height: gridSize)
        let image = NSImage(size: size, flipped: false) { _ in
            NSColor.black.set()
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
        image.isTemplate = true
        image.accessibilityDescription = lit ? "LightsOn: on" : "LightsOn: off"
        return image
    }
}
