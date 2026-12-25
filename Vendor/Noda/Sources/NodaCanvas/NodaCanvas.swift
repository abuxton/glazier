import AppKit
import NodaCore

// Glazier addition, not part of Noda.
/// The way in to Noda's interactive canvas for apps other than Noda.
@MainActor
public enum NodaCanvas {
    public struct Options {
        /// False lets whatever is behind the view show through.
        public var drawsBackground = true
        /// Width of pen strokes. Nil follows the store's default stroke width.
        public var penWidth: Double?
        /// Draws an element's body in place of Noda's look. Returns false to leave it to Noda.
        public var drawBody: (@Sendable (CanvasElement, _ isDraft: Bool, CGContext) -> Bool)?
        /// Called with a board position when a note is asked for: double-click, `N`, or the context menu.
        public var addNote: ((Point2D) -> Void)?

        public init() {}
    }

    public static func makeView(store: BoardStore, options: Options = Options()) -> NSView {
        let view = NodaCanvasNSView(store: store)
        view.drawsBackground = options.drawsBackground
        view.penWidth = options.penWidth
        view.drawBody = options.drawBody
        view.addNote = options.addNote
        view.showsAIActions = false
        view.acceptsFirstClick = true
        return view
    }

    /// Opens an element for typing on a canvas made by `makeView`.
    public static func beginEditing(_ elementID: UUID, in canvas: NSView) {
        (canvas as? NodaCanvasNSView)?.triggerInlineEdit(for: elementID)
    }

    /// Finishes any text being typed on a canvas, so that it reaches the store.
    public static func commitPendingEdits() {
        NotificationCenter.default.post(name: Notification.Name("NodaCommitPendingEdits"), object: nil)
    }
}
