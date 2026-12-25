import CoreGraphics
import NodaCore

/// The layers of one wet stroke, relative to its first point.
/// Unchecked because `CGPath` isn't marked Sendable, though these paths never change once made.
struct InkShape: @unchecked Sendable {
    let shadow: CGPath
    let rim: CGPath
    let body: CGPath
    let core: CGPath
    let highlight: CGPath

    init(_ element: CanvasElement) {
        let drops = InkGeometry.drops(points: element.points, width: element.strokeWidth)
        let width = element.strokeWidth
        let trimmed = Array(drops.dropFirst(drops.count / 14 + 1).dropLast(drops.count / 14 + 1))

        shadow = InkGeometry.ribbon(drops, grow: width * 0.10)
        rim = InkGeometry.ribbon(drops)
        body = InkGeometry.ribbon(drops, scale: 0.80)
        core = InkGeometry.ribbon(drops, scale: 0.42, shift: CGPoint(x: 0.10, y: 0.16))
        highlight = InkGeometry.ribbon(trimmed, scale: 0.13, shift: CGPoint(x: -0.26, y: -0.40))
    }
}
