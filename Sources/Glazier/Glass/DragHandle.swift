import AppKit

/// The strip along the top of the glass that moves the window. The canvas below takes every other drag.
final class DragHandle: NSView {
    static let height: CGFloat = 22

    override func mouseDown(with event: NSEvent) {
        window?.performDrag(with: event)
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .openHand)
    }

    override func draw(_ dirtyRect: NSRect) {
        let grip = NSRect(x: bounds.midX - 18, y: bounds.midY - 2, width: 36, height: 4)
        let shape = NSBezierPath(roundedRect: grip, xRadius: 2, yRadius: 2)
        // Light with a dark outline, to show over any desktop.
        NSColor(white: 1, alpha: 0.8).setFill()
        NSColor(white: 0, alpha: 0.4).setStroke()
        shape.fill()
        shape.stroke()
    }
}
