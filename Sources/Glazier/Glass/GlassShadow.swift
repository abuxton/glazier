import AppKit

/// A soft shadow round the pane, in a window of its own beneath it.
/// The system's window shadow would show through clear glass, and every pen stroke would cast one.
final class GlassShadow: NSWindow {
    private static let margin: CGFloat = 44
    private let shade = CALayer()
    private let cutout = CAShapeLayer()

    init() {
        super.init(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: true)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        isReleasedWhenClosed = false
        setAccessibilityElement(false)
        let view = NSView()
        view.wantsLayer = true
        shade.shadowColor = .black
        shade.shadowOpacity = 0.42
        shade.shadowRadius = 16
        shade.shadowOffset = CGSize(width: 0, height: -9)
        cutout.fillRule = .evenOdd
        shade.mask = cutout
        view.layer?.addSublayer(shade)
        contentView = view
    }

    /// Fits the shadow round a pane at `frame`, leaving the area under the glass clear.
    func surround(_ frame: CGRect) {
        setFrame(frame.insetBy(dx: -Self.margin, dy: -Self.margin), display: false)
        let area = CGRect(origin: .zero, size: self.frame.size)
        let pane = CGPath(
            roundedRect: area.insetBy(dx: Self.margin, dy: Self.margin),
            cornerWidth: GlassEdge.cornerRadius, cornerHeight: GlassEdge.cornerRadius, transform: nil
        )
        let outside = CGMutablePath()
        outside.addRect(area)
        outside.addPath(pane)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        shade.frame = area
        shade.shadowPath = pane
        cutout.path = outside
        CATransaction.commit()
    }
}
