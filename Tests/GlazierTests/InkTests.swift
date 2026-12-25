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

    /// The first version saved strokes in Noda's default ink, which Noda shows near-white on a dark canvas.
    @Test(arguments: [false, true]) func oldStrokesStayReadableInDarkMode(darkMode: Bool) throws {
        let stroke = CanvasElement(
            kind: .freehand, frame: Rect2D(x: 20, y: 50, width: 160, height: 1),
            points: (0..<40).map { Point2D(x: 20 + Double($0) * 4, y: 50) }, strokeColor: .ink, strokeWidth: 9
        )
        var document = BoardDocument(title: "Old board", themePreset: .adaptive)
        document.elements = [stroke]

        let width = 200, height = 100
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let context = try #require(CGContext(
            data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        let ink = LiquidInk(cache: InkCache())
        var overlay = CanvasRenderOverlay(darkMode: darkMode, drawsBackground: false)
        overlay.drawBody = { element, isDraft, context in
            ink.draw(element, isDraft: isDraft, in: context)
            return true
        }
        CanvasRenderer.draw(document: document, in: context, viewSize: CGSize(width: width, height: height), overlay: overlay)

        let red = Int(pixels[(50 * width + 100) * 4])
        if darkMode { #expect(red > 160) } else { #expect(red < 100) }
    }
}
