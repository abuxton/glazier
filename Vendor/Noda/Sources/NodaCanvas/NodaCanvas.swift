import AppKit
import NodaCore

// Glazier addition, not part of Noda.
/// The way in to Noda's interactive canvas for apps other than Noda.
@MainActor
public enum NodaCanvas {
    /// Makes a canvas that shows and edits `store`.
    ///
    /// Pass `drawsBackground: false` to let whatever is behind the view show through.
    public static func makeView(store: BoardStore, drawsBackground: Bool = true) -> NSView {
        let view = NodaCanvasNSView(store: store)
        view.drawsBackground = drawsBackground
        view.showsAIActions = false
        view.acceptsFirstClick = true
        return view
    }

    /// Finishes any text being typed on a canvas, so that it reaches the store.
    public static func commitPendingEdits() {
        NotificationCenter.default.post(name: Notification.Name("NodaCommitPendingEdits"), object: nil)
    }
}
