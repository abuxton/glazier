import AppKit
import NodaCore

/// A round colour button that looks like a drop of ink.
final class SwatchButton: NSButton {
    private let tone: InkTone
    var isChosen = false {
        didSet { if isChosen != oldValue { needsDisplay = true } }
    }

    init(title: String, color: CanvasColor, target: AnyObject, action: Selector) {
        tone = InkTone(color)
        super.init(frame: .zero)
        self.title = title
        self.target = target
        self.action = action
        isBordered = false
        toolTip = title
        setAccessibilityLabel(title)
        widthAnchor.constraint(equalToConstant: 28).isActive = true
        heightAnchor.constraint(equalToConstant: 28).isActive = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func accessibilityValue() -> Any? { isChosen ? "selected" : "" }

    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        let drop = bounds.insetBy(dx: 5, dy: 5)
        fill(drop, tone.rim, context)
        fill(drop.insetBy(dx: 1.8, dy: 1.8), tone.body.copy(alpha: 1) ?? tone.body, context)
        let shine = CGRect(x: drop.minX + 4.5, y: isFlipped ? drop.minY + 3 : drop.maxY - 7, width: 6, height: 4)
        fill(shine, CGColor(gray: 1, alpha: 0.85), context)
        if isChosen {
            context.setStrokeColor(NSColor.labelColor.cgColor)
            context.setLineWidth(2)
            context.strokeEllipse(in: bounds.insetBy(dx: 1.5, dy: 1.5))
        }
    }

    private func fill(_ rect: CGRect, _ color: CGColor, _ context: CGContext) {
        context.setFillColor(color)
        context.fillEllipse(in: rect)
    }
}
