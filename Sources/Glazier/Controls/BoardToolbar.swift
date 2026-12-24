import AppKit
import NodaCore

/// The small glass toolbar on the board: select, pen and note, then colours for the pen or the selected note.
final class BoardToolbar: NSView {
    private let store: BoardStore
    private let notes: StickyNotes
    private let onAddNote: () -> Void
    private let glass = NSGlassEffectView()
    private let stack = NSStackView()
    private lazy var selectButton = toolButton("cursorarrow", "Select (V)", #selector(chooseSelect))
    private lazy var penButton = toolButton("paintbrush.pointed.fill", "Pen (P)", #selector(choosePen))
    private lazy var noteButton = toolButton("note.text.badge.plus", "Add note (N)", #selector(addNote))
    private lazy var pens = PenColor.allCases.map {
        SwatchButton(title: $0.title, color: $0.color, target: self, action: #selector(choosePenColor))
    }
    private lazy var papers = NoteColor.allCases.map {
        SwatchButton(title: $0.title, color: $0.color, target: self, action: #selector(chooseNoteColor))
    }

    init(store: BoardStore, onAddNote: @escaping () -> Void) {
        self.store = store
        self.notes = StickyNotes(store: store)
        self.onAddNote = onAddNote
        super.init(frame: .zero)
        stack.orientation = .horizontal
        stack.spacing = 4
        stack.edgeInsets = NSEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        for view in [selectButton, penButton, noteButton] + pens + papers { stack.addArrangedSubview(view) }
        stack.setCustomSpacing(12, after: noteButton)
        glass.cornerRadius = 20
        glass.contentView = stack
        addSubview(glass)
        setAccessibilityLabel("Board tools")
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override var fittingSize: NSSize { stack.fittingSize }

    override func layout() {
        super.layout()
        glass.frame = bounds
    }

    /// Matches the buttons to the store.
    func refresh() {
        let isPen = store.activeTool == .freehand
        let paper = notes.selected.first?.fillColor
        selectButton.contentTintColor = store.activeTool == .select ? .controlAccentColor : .labelColor
        penButton.contentTintColor = isPen ? .controlAccentColor : .labelColor
        for (button, pen) in zip(pens, PenColor.allCases) {
            button.isHidden = !isPen
            button.isChosen = store.defaultStrokeColor == pen.color
        }
        for (button, note) in zip(papers, NoteColor.allCases) {
            button.isHidden = isPen || paper == nil
            button.isChosen = paper == note.color
        }
    }

    private func toolButton(_ symbol: String, _ label: String, _ action: Selector) -> NSButton {
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: label) ?? NSImage()
        let button = ToolButton(image: image, target: self, action: action)
        button.isBordered = false
        button.toolTip = label
        button.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        button.widthAnchor.constraint(equalToConstant: 32).isActive = true
        button.heightAnchor.constraint(equalToConstant: 28).isActive = true
        return button
    }

    // MARK: - Actions

    @objc private func chooseSelect() { store.activeTool = .select }
    @objc private func choosePen() { store.activeTool = .freehand }
    @objc func addNote() { onAddNote() }

    @objc private func choosePenColor(_ sender: SwatchButton) {
        guard let index = pens.firstIndex(of: sender) else { return }
        store.defaultStrokeColor = PenColor.allCases[index].color
    }

    @objc private func chooseNoteColor(_ sender: SwatchButton) {
        guard let index = papers.firstIndex(of: sender) else { return }
        notes.recolorSelected(NoteColor.allCases[index])
    }
}

/// Works on the first click, even when another app is in front.
private final class ToolButton: NSButton {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}
