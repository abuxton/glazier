import Foundation
import NodaCore
import Testing
@testable import Glazier

@MainActor
struct BoardSessionTests {
    let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("GlazierTests-\(UUID().uuidString)", isDirectory: true)

    private func box() -> CanvasElement {
        CanvasElement(kind: .rectangle, frame: Rect2D(x: 10, y: 20, width: 100, height: 50), text: "Hello")
    }

    @Test func startsWithAnEmptyBoardAndWritesNothing() {
        let session = BoardSession(directory: directory)
        #expect(session.store.document.elements.isEmpty)
        #expect(!FileManager.default.fileExists(atPath: directory.path))
    }

    @Test func savedDrawingsComeBack() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let first = BoardSession(directory: directory)
        let element = box()
        first.store.addElement(element)
        first.save()

        let second = BoardSession(directory: directory)
        #expect(second.store.document.elements.map(\.id) == [element.id])
        #expect(second.store.document.elements.first?.text == "Hello")
    }

    @Test func savesPlainJSONInTheGivenFolder() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let session = BoardSession(directory: directory)
        session.store.addElement(box())
        session.save()
        let data = try Data(contentsOf: directory.appendingPathComponent("board.json"))
        #expect(try JSONSerialization.jsonObject(with: data) is [String: Any])
    }

    @Test func keepsAnUnreadableBoardInsteadOfOverwritingIt() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let broken = Data("not json".utf8)
        try broken.write(to: directory.appendingPathComponent("board.json"))

        let session = BoardSession(directory: directory)
        session.store.addElement(box())
        session.save()

        let kept = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.hasPrefix("board-unreadable-") }
        #expect(try kept.map { try Data(contentsOf: $0) } == [broken])
    }
}
