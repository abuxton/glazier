import AppKit

/// The bevel round the pane: light from the top left, shade at the bottom right.
/// Made of vector layers, so it needs no bitmap of its own and never takes clicks.
final class GlassEdge: NSView {
    static let cornerRadius: CGFloat = 22
    private static let depth: CGFloat = 7

    private let rim = GlassEdge.ring([(1, 0.62), (1, 0.16), (0, 0.10), (0, 0.30)])
    private let outerLine = GlassEdge.ring([(1, 0.95), (1, 0.45), (0, 0.30), (0, 0.45)])
    private let glint = GlassEdge.ring([(1, 1.0), (1, 0.35), (1, 0.12), (1, 0.55)])
    private let innerLine = GlassEdge.ring([(0, 0.22), (0, 0.08), (1, 0.30), (1, 0.75)])

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        for part in [rim, innerLine, glint, outerLine] { layer?.addSublayer(part) }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override var isFlipped: Bool { true }
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        shape(rim, from: 0, to: Self.depth)
        shape(outerLine, from: 0, to: 1)
        shape(glint, from: 1, to: 2.4)
        shape(innerLine, from: Self.depth - 1, to: Self.depth)
        CATransaction.commit()
    }

    /// Cuts `part` down to the band between two depths from the edge.
    private func shape(_ part: CAGradientLayer, from outer: CGFloat, to inner: CGFloat) {
        part.frame = bounds
        let band = CGMutablePath()
        for depth in [outer, inner] {
            let rect = bounds.insetBy(dx: depth, dy: depth)
            let radius = max(min(Self.cornerRadius - depth, rect.width / 2, rect.height / 2), 0)
            band.addRoundedRect(in: rect, cornerWidth: radius, cornerHeight: radius)
        }
        (part.mask as? CAShapeLayer)?.path = band
    }

    private static func ring(_ stops: [(gray: CGFloat, alpha: CGFloat)]) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.colors = stops.map { CGColor(gray: $0.gray, alpha: $0.alpha) }
        gradient.locations = [0, 0.38, 0.66, 1]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        let mask = CAShapeLayer()
        mask.fillRule = .evenOdd
        gradient.mask = mask
        return gradient
    }
}
