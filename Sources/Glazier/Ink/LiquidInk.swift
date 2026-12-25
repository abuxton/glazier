import CoreGraphics
import NodaCore

/// Draws a stroke as wet liquid on glass: shadow, dark pooled rim, bright body and a highlight.
struct LiquidInk: Sendable {
    let cache: InkCache

    func draw(_ element: CanvasElement, isDraft: Bool, in context: CGContext) {
        guard let origin = element.points.first else { return }
        let shape = isDraft ? InkShape(element) : cache.shape(for: element)
        let tone = InkTone(element.strokeColor)
        let width = element.strokeWidth

        context.saveGState()
        context.translateBy(x: origin.x, y: origin.y)

        context.translateBy(x: width * 0.08, y: width * 0.24)
        fill(shape.shadow, CGColor(gray: 0, alpha: 0.10), context)
        fill(shape.rim, CGColor(gray: 0, alpha: 0.18), context)
        context.translateBy(x: -width * 0.08, y: -width * 0.24)

        fill(shape.rim, tone.rim, context)
        fill(shape.body, tone.body, context)
        fill(shape.core, tone.core, context)
        fill(shape.highlight, CGColor(gray: 1, alpha: 0.88), context)
        context.restoreGState()
    }

    private func fill(_ path: CGPath, _ color: CGColor, _ context: CGContext) {
        context.setFillColor(color)
        context.addPath(path)
        context.fillPath(using: .winding)
    }
}

/// The shades of one pen colour.
struct InkTone {
    let rim: CGColor
    let body: CGColor
    let core: CGColor

    init(_ color: CanvasColor) {
        let c = color.rgba
        func shade(_ amount: Double, toward target: Double, alpha: Double) -> CGColor {
            func mix(_ v: Double) -> Double { v + (target - v) * amount }
            return CGColor(srgbRed: mix(c.r), green: mix(c.g), blue: mix(c.b), alpha: alpha)
        }
        rim = shade(0.42, toward: 0, alpha: 0.78)
        body = shade(0, toward: 0, alpha: 0.86)
        core = shade(0.38, toward: 1, alpha: 0.42)
    }
}
