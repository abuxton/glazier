import Foundation
import NodaCore
import os

/// The open board and the JSON file it lives in.
@MainActor
final class BoardSession {
    private static let log = Logger(subsystem: "Glazier", category: "board")

    let store: BoardStore

    init(directory: URL) {
        let file = directory.appendingPathComponent("board.json")
        let workspace = WorkspaceManager(
            rootURL: directory,
            thumbnailCacheURL: directory.appendingPathComponent(".thumbnails", isDirectory: true)
        )
        store = BoardStore(workspace: workspace, loadInitialWorkspace: false)
        store.document = Self.load(file) ?? Self.emptyBoard()
        store.document.background = .plain // Glass has no grid.
        store.defaultStrokeColor = PenColor.cyan.color
        store.currentFileURL = file
        store.selectPage(store.document.activePageID)
    }

    func save() {
        guard store.hasUnsavedChanges else { return }
        store.saveCurrentBoard()
        if store.hasUnsavedChanges {
            Self.log.error("Could not save the board: \(self.store.statusMessage ?? "unknown error")")
        }
    }

    private static func emptyBoard() -> BoardDocument {
        BoardDocument(title: "Glazier", background: .plain, themePreset: .adaptive)
    }

    private static func load(_ file: URL) -> BoardDocument? {
        guard FileManager.default.fileExists(atPath: file.path) else { return nil }
        do {
            return try BoardDocument.decodeJSON(from: Data(contentsOf: file))
        } catch {
            log.error("Could not read the board, keeping a copy: \(error.localizedDescription)")
            keepUnreadable(file)
            return nil
        }
    }

    /// Moves the file aside, so that the next save cannot overwrite it.
    private static func keepUnreadable(_ file: URL) {
        let stamp = Int(Date().timeIntervalSince1970)
        let kept = file.deletingLastPathComponent().appendingPathComponent("board-unreadable-\(stamp).json")
        do {
            try FileManager.default.moveItem(at: file, to: kept)
        } catch {
            log.error("Could not move the unreadable board aside: \(error.localizedDescription)")
        }
    }
}
