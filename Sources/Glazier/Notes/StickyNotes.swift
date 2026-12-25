import NodaCore

/// Adds and recolours notes. Noda's own sticky element holds them, and its editor moves, resizes and undoes them.
@MainActor
struct StickyNotes {
    static let size = Size2D(width: 200, height: 170)
    let store: BoardStore

    /// The notes selected now, if notes are all that is selected.
    var selected: [CanvasElement] {
        let elements = store.selectedElements
        return elements.allSatisfy { $0.kind == .stickyNote } ? elements : []
    }

    @discardableResult
    func add(at center: Point2D, color: NoteColor = .yellow) -> CanvasElement {
        let note = CanvasElement(
            kind: .stickyNote,
            frame: Rect2D(
                x: center.x - Self.size.width / 2, y: center.y - Self.size.height / 2,
                width: Self.size.width, height: Self.size.height
            ),
            fontSize: 17,
            textColor: .ink,
            strokeColor: .ink,
            fillColor: color.color,
            fillStyle: .solid,
            zIndex: store.nextZIndex()
        )
        store.activeTool = .select
        store.addElement(note)
        store.scheduleAutoSave()
        return note
    }

    func recolorSelected(_ color: NoteColor) {
        guard !selected.isEmpty else { return }
        store.updateSelectedElements { $0.fillColor = color.color }
        store.scheduleAutoSave()
    }
}
