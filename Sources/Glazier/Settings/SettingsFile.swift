import Foundation
import os

struct Settings: Codable, Equatable, Sendable {
    var glass: GlassStyle = .clear
}

/// Preferences kept as JSON beside the board.
struct SettingsFile: Sendable {
    private static let log = Logger(subsystem: "Glazier", category: "settings")
    let url: URL

    init(directory: URL) {
        url = directory.appendingPathComponent("settings.json")
    }

    /// Gives the defaults when there is no file yet, or it can't be read. Only a missing file goes unlogged.
    func load() -> Settings {
        guard FileManager.default.fileExists(atPath: url.path) else { return Settings() }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(Settings.self, from: data)
        } catch {
            Self.log.error("Using default settings: \(error.localizedDescription)")
            return Settings()
        }
    }

    func save(_ settings: Settings) {
        do {
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true
            )
            try JSONEncoder().encode(settings).write(to: url, options: .atomic)
        } catch {
            Self.log.error("Could not save settings: \(error.localizedDescription)")
        }
    }
}
