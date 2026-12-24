import CoreGraphics
import NodaCore
import Testing
@testable import Glazier

struct InkTests {
    private func line(step: Double, count: Int = 20) -> [Point2D] {
        (0..<count).map { Point2D(x: Double($0) * step, y: 0) }
    }

    private func middleRadius(_ drops: [InkDrop]) -> CGFloat { drops[drops.count / 2].radius }

    @Test func fastInkRunsThinner() {
        let slow = InkGeometry.drops(points: line(step: 4), width: 10)
        let fast = InkGeometry.drops(points: line(step: 40), width: 10)
        #expect(middleRadius(fast) < middleRadius(slow) * 0.8)
    }

    @Test func aTapLeavesOneRoundDrop() {
        #expect(InkGeometry.drops(points: [Point2D(x: 5, y: 5)], width: 10) == [InkDrop(center: .zero, radius: 5)])
        #expect(InkGeometry.drops(points: [], width: 10).isEmpty)
    }

    @Test func inkHasNoHolesWhereItTurnsBackOrCrossesItself() {
        let points = [(0, 0), (60, 0), (4, 4), (60, 30), (30, -30), (30, 40)].map { Point2D(x: $0.0, y: $0.1) }
        let drops = InkGeometry.drops(points: points, width: 10)
        let ribbon = InkGeometry.ribbon(drops)
        #expect(drops.allSatisfy { ribbon.contains($0.center, using: .winding) })
    }

    @Test func movingAStrokeReusesItsShape() {
        let cache = InkCache()
        var stroke = CanvasElement(
            kind: .freehand, frame: Rect2D(x: 0, y: 0, width: 80, height: 1), points: line(step: 4), strokeWidth: 9
        )
        _ = cache.shape(for: stroke)
        stroke.points = stroke.points.map { Point2D(x: $0.x + 200, y: $0.y + 50) }
        _ = cache.shape(for: stroke)
        #expect(cache.count == 1)
    }

    @Test func pensAreBrightAndDifferent() {
        #expect(PenColor.allCases.count >= 9)
        #expect(Set(PenColor.allCases.map(\.color)).count == PenColor.allCases.count)
    }
}
