import AppKit
import NodaCore
import Testing
@testable import Glazier

@MainActor
struct CanvasTests {
    private let size = CGSize(width: 600, height: 400)

    private func makeStore() -> BoardStore {
        BoardSession(directory: FileManager.default.temporaryDirectory
            .appendingPathComponent("GlazierTests-\(UUID().uuidString)")).store
    }

    @Test func draggingWithTheDrawToolAddsAStroke() throws {
        let store = makeStore()
        let panel = GlassPanel(frame: CGRect(origin: .zero, size: size), joinsAllSpaces: false)
        let content = PaneView(size: size, store: store, style: .clear, ink: InkCache())
        panel.contentView = content
        content.layoutSubtreeIfNeeded()
        store.activeTool = .freehand

        func event(_ type: NSEvent.EventType, _ x: CGFloat) throws -> NSEvent {
            try #require(NSEvent.mouseEvent(
                with: type, location: CGPoint(x: x, y: 200), modifierFlags: [], timestamp: 0,
                windowNumber: panel.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
            ))
        }
        content.canvas.mouseDown(with: try event(.leftMouseDown, 100))
        for x in stride(from: CGFloat(110), through: 200, by: 10) {
            content.canvas.mouseDragged(with: try event(.leftMouseDragged, x))
        }
        content.canvas.mouseUp(with: try event(.leftMouseUp, 200))

        #expect(store.document.elements.map(\.kind) == [.freehand])
        #expect((store.document.elements.first?.points.count ?? 0) > 5)
    }

    @Test(arguments: [(true, 255), (false, 0)])
    func backgroundIsOnlyFilledWhenAskedFor(drawsBackground: Bool, alpha: Int) throws {
        let context = try #require(CGContext(
            data: nil, width: 20, height: 20, bitsPerComponent: 8, bytesPerRow: 80,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        CanvasRenderer.draw(
            document: BoardDocument(background: .plain), in: context, viewSize: CGSize(width: 20, height: 20),
            overlay: CanvasRenderOverlay(drawsBackground: drawsBackground)
        )
        let bytes = try #require(context.data).assumingMemoryBound(to: UInt8.self)
        #expect(Int(bytes[3]) == alpha)
    }
}
