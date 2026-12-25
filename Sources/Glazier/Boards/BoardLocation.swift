import Foundation

enum BoardLocation {
    /// Trying things out, not in everyday use. Trial glass stays on one desktop, out of the owner's way.
    static var isTrial: Bool { trialPath != nil }

    /// `~/Library/Application Support/Glazier`, or the folder in `GLAZIER_DATA_DIR` for trying things out.
    static var directory: URL {
        if let trialPath { return URL(fileURLWithPath: trialPath, isDirectory: true) }
        return URL.applicationSupportDirectory.appendingPathComponent("Glazier", isDirectory: true)
    }

    private static var trialPath: String? {
        guard let path = ProcessInfo.processInfo.environment["GLAZIER_DATA_DIR"], !path.isEmpty else { return nil }
        return path
    }
}
