import AppKit
import NodaCanvas
import NodaCore

/// Builds what is inside the panel: glass, then a drag handle above the canvas.
@MainActor
enum GlassContent {
    static func make(size: CGSize, store: BoardStore) -> (glass: NSView, canvas: NSView) {
        let content = NSView(frame: CGRect(origin: .zero, size: size))

        let canvas = NodaCanvas.makeView(store: store, drawsBackground: false)
        canvas.frame = CGRect(x: 0, y: 0, width: size.width, height: size.height - DragHandle.height)
        canvas.autoresizingMask = [.width, .height]
        canvas.setAccessibilityLabel("Board")
        content.addSubview(canvas)

        let handle = DragHandle(frame: CGRect(
            x: 0, y: size.height - DragHandle.height, width: size.width, height: DragHandle.height
        ))
        handle.autoresizingMask = [.width, .minYMargin]
        content.addSubview(handle)

        let glass = NSGlassEffectView(frame: content.frame)
        glass.cornerRadius = 20
        glass.contentView = content
        return (glass, canvas)
    }
}
