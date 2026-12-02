import AppKit

/// The LightsOn mark: an open eye (awake) and a closed, lashed eye (asleep).
/// Paths are drawn on an 18 x 18 grid, origin bottom-left.
enum Eye {
    static let gridSize: CGFloat = 18
    static let lineWidth: CGFloat = 1.6

    /// Almond outline of the open eye.
    static func openOutline() -> NSBezierPath {
        let path = NSBezierPath()
        path.move(to: NSPoint(x: 2, y: 9))
        path.curve(to: NSPoint(x: 16, y: 9),
                   controlPoint1: NSPoint(x: 5.5, y: 14.6),
                   controlPoint2: NSPoint(x: 12.5, y: 14.6))
        path.curve(to: NSPoint(x: 2, y: 9),
                   controlPoint1: NSPoint(x: 12.5, y: 3.4),
                   controlPoint2: NSPoint(x: 5.5, y: 3.4))
        path.close()
        path.lineJoinStyle = .round
        return path
    }

    static func pupil() -> NSBezierPath {
        NSBezierPath(ovalIn: NSRect(x: 9 - 2.6, y: 9 - 2.6, width: 5.2, height: 5.2))
    }

    /// Closed lid curving down, with three lashes.
    static func closedLid() -> NSBezierPath {
        let path = NSBezierPath()
        path.move(to: NSPoint(x: 2, y: 10))
        path.curve(to: NSPoint(x: 16, y: 10),
                   controlPoint1: NSPoint(x: 5, y: 5.5),
                   controlPoint2: NSPoint(x: 13, y: 5.5))
        path.move(to: NSPoint(x: 9, y: 6.6))
        path.line(to: NSPoint(x: 9, y: 3.6))
        path.move(to: NSPoint(x: 4.3, y: 7.8))
        path.line(to: NSPoint(x: 3.0, y: 5.2))
        path.move(to: NSPoint(x: 13.7, y: 7.8))
        path.line(to: NSPoint(x: 15.0, y: 5.2))
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        return path
    }

    /// Template image for the menu bar; macOS tints it for light/dark mode.
    static func menuBarImage(open: Bool) -> NSImage {
        let size = NSSize(width: gridSize, height: gridSize)
        let image = NSImage(size: size, flipped: false) { _ in
            NSColor.black.set()
            if open {
                let outline = openOutline()
                outline.lineWidth = lineWidth
                outline.stroke()
                pupil().fill()
            } else {
                let lid = closedLid()
                lid.lineWidth = lineWidth
                lid.stroke()
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = open ? "LightsOn: awake" : "LightsOn: paused"
        return image
    }
}
