import AppKit
import NodaCanvas
import NodaCore

/// Shows, hides and places the pane of glass.
@MainActor
final class GlassController: NSObject {
    private let makeSession: () -> BoardSession
    private var session: BoardSession?
    private let settingsFile: SettingsFile
    private let ink = InkCache()
    private let shadow = GlassShadow()
    private var panel: GlassPanel?
    private var pane: PaneView?
    private var placement: DisplayPlacement?

    /// The look of the glass. Remembered between launches.
    var style: GlassStyle {
        didSet {
            guard style != oldValue else { return }
            pane?.style = style
            settingsFile.save(Settings(glass: style))
        }
    }

    init(settingsFile: SettingsFile, makeSession: @escaping () -> BoardSession) {
        self.settingsFile = settingsFile
        self.makeSession = makeSession
        style = settingsFile.load().glass
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    var isVisible: Bool { panel?.isVisible ?? false }
    var isDrawing: Bool { isVisible && session?.store.activeTool == .freehand }

    func toggle() {
        isVisible ? hide() : show()
    }

    func show() {
        guard !isVisible, let frame = frameToShow() else { return }
        let store = openSession().store
        let panel = self.panel ?? makePanel(frame: frame)
        panel.setFrame(frame, display: false)
        let pane = PaneView(size: frame.size, store: store, style: style, ink: ink)
        self.pane = pane
        panel.contentView = pane
        shadow.surround(panel.frame)
        panel.makeKeyAndOrderFront(nil)
        panel.addChildWindow(shadow, ordered: .below)
        panel.makeFirstResponder(pane.canvas)
        rememberPlacement()
    }

    /// Hiding drops the views and their drawing caches, so a hidden board draws nothing and holds little.
    func hide() {
        guard let panel, isVisible else { return }
        save()
        panel.removeChildWindow(shadow)
        shadow.orderOut(nil)
        panel.orderOut(nil)
        panel.contentView = nil
        pane = nil
        ink.removeAll()
        CanvasRenderCache.shared.clearAll()
    }

    func toggleDrawing() {
        let draw = !isDrawing
        show()
        session?.store.activeTool = draw ? .freehand : .select
    }

    /// The glass may already show while another app has the keyboard, so the panel takes it first:
    /// otherwise the new note's editor opens but typing goes to the other app.
    func addNote() {
        show()
        panel?.makeKeyAndOrderFront(nil)
        pane?.addNote()
    }

    func moveToNextDisplay() {
        show()
        guard let panel, let placement,
              let next = Display.next(after: placement.display.id, in: NSScreen.displays) else { return }
        panel.setFrame(placement.frame(on: next), display: true)
        self.placement = DisplayPlacement(frame: panel.frame, on: next)
    }

    func save() {
        guard let session else { return }
        NodaCanvas.commitPendingEdits()
        session.save()
    }

    // MARK: - Parts

    private func openSession() -> BoardSession {
        if let session { return session }
        let opened = makeSession()
        session = opened
        return opened
    }

    private func makePanel(frame: CGRect) -> GlassPanel {
        let made = GlassPanel(frame: frame, joinsAllSpaces: !BoardLocation.isTrial)
        made.delegate = self
        panel = made
        return made
    }

    // MARK: - Placement

    private func frameToShow() -> CGRect? {
        if let placement { return placement.frame(on: connected(placement.display.id) ?? placement.display) }
        guard let area = NSScreen.main?.visibleFrame else { return nil }
        return area.insetBy(dx: area.width * 0.15, dy: area.height * 0.15)
    }

    private func connected(_ id: CGDirectDisplayID) -> Display? {
        NSScreen.displays.first { $0.id == id } ?? NSScreen.main?.display
    }

    private func rememberPlacement() {
        guard let panel, let display = panel.screen?.display else { return }
        placement = DisplayPlacement(frame: panel.frame, on: display)
    }

    /// A display was added, removed or resized: fit the glass to its display again.
    @objc private func screensChanged() {
        guard isVisible, let panel, let placement, let target = connected(placement.display.id) else { return }
        let frame = placement.frame(on: target)
        panel.setFrame(frame, display: true)
        self.placement = DisplayPlacement(frame: frame, on: target)
    }
}

extension GlassController: NSWindowDelegate {
    func windowDidMove(_ notification: Notification) { rememberUserChange() }
    func windowDidResize(_ notification: Notification) {
        if let panel { shadow.surround(panel.frame) }
    }

    func windowDidEndLiveResize(_ notification: Notification) { rememberUserChange() }

    /// macOS also moves windows when a display goes away. Those moves are not the user's choice, so skip them.
    private func rememberUserChange() {
        guard isVisible, let placement, NSScreen.displays.contains(placement.display) else { return }
        rememberPlacement()
    }
}

extension GlassController {
    @objc func undoBoard(_ sender: Any?) {
        NodaCanvas.commitPendingEdits()
        session?.store.undo()
    }

    @objc func redoBoard(_ sender: Any?) { session?.store.redo() }
    @objc func copy(_ sender: Any?) { session?.store.copySelectedElements() }
    @objc func paste(_ sender: Any?) { session?.store.pasteFromClipboard() }
    @objc func selectAll(_ sender: Any?) { session?.store.selectAll() }
}
