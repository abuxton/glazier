import CoreGraphics
import NodaCore
import os

/// Keeps the shapes of finished strokes, so that redrawing the board doesn't rebuild them.
final class InkCache: Sendable {
    /// Unchanged by moving a stroke, because shapes are relative to its first point.
    private struct Key: Hashable {
        let id: String
        let count: Int
        let width: Double
        let reachX: Int
        let reachY: Int

        init(_ element: CanvasElement) {
            id = element.id.uuidString
            count = element.points.count
            width = element.strokeWidth
            let first = element.points.first ?? .zero, last = element.points.last ?? .zero
            reachX = Int(((last.x - first.x) * 8).rounded())
            reachY = Int(((last.y - first.y) * 8).rounded())
        }
    }

    private let shapes = OSAllocatedUnfairLock<[Key: InkShape]>(initialState: [:])

    var count: Int { shapes.withLock { $0.count } }

    func shape(for element: CanvasElement) -> InkShape {
        let key = Key(element)
        if let known = shapes.withLock({ $0[key] }) { return known }
        let made = InkShape(element)
        shapes.withLock { $0[key] = made }
        return made
    }

    func removeAll() {
        shapes.withLock { $0 = [:] }
    }
}
