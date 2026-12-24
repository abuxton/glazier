import CoreGraphics
import NodaCore

/// Draws a note as paper held on the glass by a strip of clear tape. Noda draws the text.
enum PaperNote {
    static func draw(_ element: CanvasElement, in context: CGContext) {
        let frame = element.frame.standardized.cgRect
        let paper = CGPath(roundedRect: frame, cornerWidth: 3, cornerHeight: 3, transform: nil)

        context.saveGState()
        context.setShadow(offset: CGSize(width: 0, height: -5), blur: 12, color: CGColor(gray: 0, alpha: 0.38))
        context.setFillColor(element.fillColor.cgColor(darkCanvas: false).copy(alpha: 0.96) ?? CGColor(gray: 1, alpha: 0.96))
        context.addPath(paper)
        context.fillPath()
        context.restoreGState()

        drawLight(on: paper, frame: frame, in: context)
        drawTape(above: frame, in: context)
    }

    /// Paper catches a little more light at the top and falls away at the bottom.
    private static func drawLight(on paper: CGPath, frame: CGRect, in context: CGContext) {
        let colors = [CGColor(gray: 1, alpha: 0.28), CGColor(gray: 1, alpha: 0), CGColor(gray: 0, alpha: 0.07)]
        guard let gradient = CGGradient(colorsSpace: nil, colors: colors as CFArray, locations: [0, 0.45, 1]) else { return }
        context.saveGState()
        context.addPath(paper)
        context.clip()
        context.drawLinearGradient(
            gradient, start: CGPoint(x: frame.minX, y: frame.minY), end: CGPoint(x: frame.minX, y: frame.maxY), options: []
        )
        context.restoreGState()
    }

    private static func drawTape(above frame: CGRect, in context: CGContext) {
        let width = min(max(frame.width * 0.34, 36), 84)
        let tape = CGRect(x: frame.midX - width / 2, y: frame.minY - 11, width: width, height: 18)
        context.saveGState()
        context.setFillColor(CGColor(srgbRed: 0.93, green: 0.97, blue: 1, alpha: 0.52))
        context.fill(tape)
        context.setFillColor(CGColor(gray: 1, alpha: 0.55))
        context.fill(CGRect(x: tape.minX, y: tape.minY, width: tape.width, height: 1.2))
        context.setStrokeColor(CGColor(gray: 0, alpha: 0.16))
        context.setLineWidth(0.6)
        context.stroke(tape)
        context.restoreGState()
    }
}
