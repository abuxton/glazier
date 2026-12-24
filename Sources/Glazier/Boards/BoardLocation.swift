import Foundation

enum BoardLocation {
    /// `~/Library/Application Support/Glazier`, or the folder in `GLAZIER_DATA_DIR` for trying things out.
    static var directory: URL {
        if let path = ProcessInfo.processInfo.environment["GLAZIER_DATA_DIR"], !path.isEmpty {
            return URL(fileURLWithPath: path, isDirectory: true)
        }
        return URL.applicationSupportDirectory.appendingPathComponent("Glazier", isDirectory: true)
    }
}
