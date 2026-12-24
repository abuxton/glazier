import CoreGraphics
import NodaCore

/// One round drop along a stroke. A stroke is a run of these joined up.
struct InkDrop: Equatable, Sendable {
    var center: CGPoint
    var radius: CGFloat
}

/// Turns the plain points of a stroke into liquid shapes.
enum InkGeometry {
    /// Drops along a smooth line through `points`, relative to the first point.
    ///
    /// Points are recorded at a steady rate, so far apart means fast. Fast ink runs thinner.
    static func drops(points: [Point2D], width: Double) -> [InkDrop] {
        guard let origin = points.first, width > 0 else { return [] }
        let line = points.map { CGPoint(x: $0.x - origin.x, y: $0.y - origin.y) }
        guard line.count > 1 else { return [InkDrop(center: .zero, radius: width / 2)] }

        let flow = smoothed(widthFactors(line))
        let step = max(width * 0.18, 0.8)
        var drops: [InkDrop] = []
        for index in 0..<(line.count - 1) {
            let before = line[max(index - 1, 0)], start = line[index]
            let end = line[index + 1], after = line[min(index + 2, line.count - 1)]
            let count = max(Int((distance(start, end) / step).rounded(.up)), 1)
            for part in 0..<count {
                let t = CGFloat(part) / CGFloat(count)
                drops.append(InkDrop(
                    center: curve(before, start, end, after, t),
                    radius: width / 2 * (flow[index] + (flow[index + 1] - flow[index]) * t)
                ))
            }
        }
        drops.append(InkDrop(center: line[line.count - 1], radius: width / 2 * flow[flow.count - 1]))
        return tapered(drops, over: width * 1.4)
    }

    /// One shape covering all the drops, with their radii scaled, grown and moved.
    ///
    /// Gentle runs become a single outline, which is quick to fill. Where the line turns more tightly
    /// than its own width an outline would fold over itself, so round drops fill in there instead.
    static func ribbon(_ drops: [InkDrop], scale: CGFloat = 1, grow: CGFloat = 0, shift: CGPoint = .zero) -> CGPath {
        let path = CGMutablePath()
        let moved = drops.map { drop in
            // The shift follows the radius, so that a highlight stays inside thin parts.
            InkDrop(
                center: CGPoint(x: drop.center.x + shift.x * drop.radius, y: drop.center.y + shift.y * drop.radius),
                radius: max(drop.radius * scale + grow, 0.1)
            )
        }
        guard let first = moved.first, let last = moved.last else { return path }
        addDisc(first, to: path)
        guard moved.count > 1 else { return path }

        var run = [first]
        for index in 1..<(moved.count - 1) {
            run.append(moved[index])
            if turnsTightly(moved[index - 1], moved[index], moved[index + 1]) {
                addDisc(moved[index], to: path)
                addOutline(run, to: path)
                run = [moved[index]]
            }
        }
        run.append(last)
        addOutline(run, to: path)
        addDisc(last, to: path)
        return path
    }

    // MARK: - Steps

    private static func widthFactors(_ line: [CGPoint]) -> [CGFloat] {
        var factors = zip(line, line.dropFirst()).map { 1.2 - 0.55 * min(distance($0, $1) / 30, 1) }
        factors.append(factors[factors.count - 1])
        return factors
    }

    private static func smoothed(_ values: [CGFloat]) -> [CGFloat] {
        var result = values
        for index in result.indices.dropFirst() { result[index] = result[index - 1] * 0.75 + result[index] * 0.25 }
        for index in result.indices.dropLast().reversed() { result[index] = result[index + 1] * 0.5 + result[index] * 0.5 }
        return result
    }

    private static func tapered(_ drops: [InkDrop], over length: CGFloat) -> [InkDrop] {
        var travelled: [CGFloat] = [0]
        for (a, b) in zip(drops, drops.dropFirst()) { travelled.append((travelled.last ?? 0) + distance(a.center, b.center)) }
        let total = travelled.last ?? 0
        guard total > 0 else { return drops }
        return zip(drops, travelled).map { drop, at in
            let nearEnd = min(min(at, total - at) / min(length, total / 2), 1)
            return InkDrop(center: drop.center, radius: drop.radius * (0.62 + 0.38 * nearEnd * (2 - nearEnd)))
        }
    }

    private static func turnsTightly(_ a: InkDrop, _ b: InkDrop, _ c: InkDrop) -> Bool {
        let into = CGPoint(x: b.center.x - a.center.x, y: b.center.y - a.center.y)
        let out = CGPoint(x: c.center.x - b.center.x, y: c.center.y - b.center.y)
        let turn = abs(atan2(into.x * out.y - into.y * out.x, into.x * out.x + into.y * out.y))
        return turn * b.radius > 0.8 * min(hypot(into.x, into.y), hypot(out.x, out.y))
    }

    private static func addDisc(_ drop: InkDrop, to path: CGMutablePath) {
        path.addEllipse(in: CGRect(
            x: drop.center.x - drop.radius, y: drop.center.y - drop.radius,
            width: drop.radius * 2, height: drop.radius * 2
        ))
    }

    /// Goes up one side of a run of drops and back down the other.
    /// It winds the same way as a disc, so overlaps never leave holes.
    private static func addOutline(_ run: [InkDrop], to path: CGMutablePath) {
        guard run.count > 1 else { return }
        var there: [CGPoint] = [], back: [CGPoint] = []
        for index in run.indices {
            let from = run[max(index - 1, 0)].center, to = run[min(index + 1, run.count - 1)].center
            let length = distance(from, to)
            guard length > 0.001 else { continue }
            let drop = run[index]
            let side = CGPoint(x: -(to.y - from.y) / length * drop.radius, y: (to.x - from.x) / length * drop.radius)
            there.append(CGPoint(x: drop.center.x - side.x, y: drop.center.y - side.y))
            back.append(CGPoint(x: drop.center.x + side.x, y: drop.center.y + side.y))
        }
        guard there.count > 1 else { return }
        path.addLines(between: there + back.reversed())
        path.closeSubpath()
    }

    private static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(b.x - a.x, b.y - a.y) }

    /// Catmull-Rom curve from `b` to `c`.
    private static func curve(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint, _ t: CGFloat) -> CGPoint {
        func along(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat) -> CGFloat {
            let linear = (c - a) * t
            let square = (2 * a - 5 * b + 4 * c - d) * t * t
            let cube = (3 * b - a - 3 * c + d) * t * t * t
            return 0.5 * (2 * b + linear + square + cube)
        }
        return CGPoint(x: along(a.x, b.x, c.x, d.x), y: along(a.y, b.y, c.y, d.y))
    }
}
