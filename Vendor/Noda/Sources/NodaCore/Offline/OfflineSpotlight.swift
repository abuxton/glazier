import Foundation

// Glazier addition, not part of Noda.
// Stands in for Noda's SpotlightIndexer: board text stays in the board file and
// is not copied into the system search index.
enum SpotlightIndexer {
    static func indexBoard(document: BoardDocument, url: URL, folderPath: String) {}
    static func removeBoard(at url: URL) {}
}
