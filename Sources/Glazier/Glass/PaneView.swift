import AppKit
import NodaCanvas
import NodaCore

/// Everything inside the panel, back to front: glass, canvas, drag handle, toolbar and bevel.
final class PaneView: NSView {
    let canvas: NSView
    private let handle = DragHandle()
    private let toolbar: BoardToolbar
    private let edge = GlassEdge()
    private let store: BoardStore
    private var backing: NSView?

    var style: GlassStyle {
        didSet { if style != oldValue { replaceBacking() } }
    }

    init(size: CGSize, store: BoardStore, style: GlassStyle, ink: InkCache) {
        self.store = store
        self.style = style
        let notes = StickyNotes(store: store)
        let liquid = LiquidInk(cache: ink)
        let opener = NoteOpener()

        var options = NodaCanvas.Options()
        options.drawsBackground = false
        options.penWidth = 9
        options.addNote = { opener.open(notes.add(at: $0)) }
        options.drawBody = { element, isDraft, context in
            switch element.kind {
            case .freehand: liquid.draw(element, isDraft: isDraft, in: context)
            case .stickyNote: PaperNote.draw(element, in: context)
            default: return false
            }
            return true
        }
        canvas = NodaCanvas.makeView(store: store, options: options)
        opener.canvas = canvas
        toolbar = BoardToolbar(store: store) { opener.open(notes.add(at: store.viewportCenterWorld)) }

        super.init(frame: CGRect(origin: .zero, size: size))
        wantsLayer = true
        layer?.cornerRadius = GlassEdge.cornerRadius
        layer?.masksToBounds = true
        canvas.setAccessibilityLabel("Board")
        for view in [canvas, handle, toolbar, edge] { addSubview(view) }
        replaceBacking()
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(replaceBacking),
            name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil
        )
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func addNote() {
        toolbar.addNote()
    }

    /// Reading the store here makes AppKit lay out again when the tool or the selection changes.
    override func layout() {
        super.layout()
        backing?.frame = bounds
        edge.frame = bounds
        canvas.frame = CGRect(x: 0, y: 0, width: bounds.width, height: bounds.height - DragHandle.height)
        handle.frame = CGRect(
            x: 0, y: bounds.height - DragHandle.height, width: bounds.width, height: DragHandle.height
        )
        toolbar.refresh()
        let size = toolbar.fittingSize
        toolbar.frame = CGRect(x: (bounds.width - size.width) / 2, y: 18, width: size.width, height: size.height).integral
    }

    @objc private func replaceBacking() {
        let made = GlassBacking.make(
            style, reducesTransparency: NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency
        )
        made.frame = bounds
        addSubview(made, positioned: .below, relativeTo: canvas)
        backing?.removeFromSuperview()
        backing = made
    }
}

/// Opens a new note for typing on the canvas it was added to.
@MainActor
private final class NoteOpener {
    weak var canvas: NSView?

    func open(_ note: CanvasElement) {
        guard let canvas else { return }
        NodaCanvas.beginEditing(note.id, in: canvas)
    }
}
