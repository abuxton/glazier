import AppKit
import NodaCanvas
import NodaCore
import Testing
@testable import Glazier

@MainActor
struct NoteTests {
    private let size = CGSize(width: 800, height: 600)
    private let store = BoardSession(directory: FileManager.default.temporaryDirectory
        .appendingPathComponent("GlazierTests-\(UUID().uuidString)")).store

    private func makePane() -> (panel: GlassPanel, pane: PaneView) {
        let panel = GlassPanel(frame: CGRect(origin: .zero, size: size), joinsAllSpaces: false)
        let pane = PaneView(size: size, store: store, style: .clear, ink: InkCache())
        panel.contentView = pane
        pane.layoutSubtreeIfNeeded()
        return (panel, pane)
    }

    private func editor(in view: NSView) -> NSTextView? {
        view.subviews.lazy.compactMap { $0 as? NSTextView ?? editor(in: $0) }.first
    }

    @Test func doubleClickingEmptyGlassAddsANoteReadyForTyping() throws {
        let (panel, pane) = makePane()
        let click = try #require(NSEvent.mouseEvent(
            with: .leftMouseDown, location: CGPoint(x: 300, y: 300), modifierFlags: [], timestamp: 0,
            windowNumber: panel.windowNumber, context: nil, eventNumber: 0, clickCount: 2, pressure: 1
        ))
        pane.canvas.mouseDown(with: click)
        #expect(store.document.elements.map(\.kind) == [.stickyNote])

        let text = try #require(editor(in: pane.canvas))
        text.insertText("Buy putty", replacementRange: NSRange(location: 0, length: 0))
        NodaCanvas.commitPendingEdits()
        #expect(store.document.elements.first?.text == "Buy putty")
    }

    @Test func menuAndToolbarAddANoteInTheMiddle() {
        let (panel, pane) = makePane()
        defer { withExtendedLifetime(panel) {} }
        pane.addNote()
        #expect(store.document.elements.map(\.kind) == [.stickyNote])
    }

    @Test func notesComeBackAfterARestart() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("GlazierTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let first = BoardSession(directory: directory)
        let notes = StickyNotes(store: first.store)
        let note = notes.add(at: Point2D(x: 140, y: 90))
        notes.recolorSelected(.pink)
        first.store.updateSelectedElements { $0.text = "Ring the glazier" }
        first.save()

        let second = BoardSession(directory: directory)
        let back = try #require(second.store.document.elements.first)
        #expect(second.store.document.elements.count == 1)
        #expect(back.id == note.id)
        #expect(back.kind == .stickyNote)
        #expect(back.text == "Ring the glazier")
        #expect(back.fillColor == NoteColor.pink.color)
        #expect(back.frame == note.frame)
    }

    @Test func addingRecolouringAndDeletingCanBeUndone() {
        let notes = StickyNotes(store: store)
        let note = notes.add(at: Point2D(x: 0, y: 0))
        notes.recolorSelected(.blue)
        #expect(store.document.elements.first?.fillColor == NoteColor.blue.color)
        store.undo()
        #expect(store.document.elements.first?.fillColor == NoteColor.yellow.color)

        store.selectedIDs = [note.id]
        store.deleteSelectedElements()
        #expect(store.document.elements.isEmpty)
        store.undo()
        #expect(store.document.elements.map(\.id) == [note.id])
        store.undo()
        #expect(store.document.elements.isEmpty)
    }
}
