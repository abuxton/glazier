import Foundation
import Testing
@testable import Glazier

struct SettingsTests {
    let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("GlazierTests-\(UUID().uuidString)", isDirectory: true)

    @Test func glassIsClearUntilChosenOtherwise() {
        #expect(SettingsFile(directory: directory).load().glass == .clear)
    }

    @Test @MainActor func choosingFrostedIsRememberedByTheNextLaunch() {
        defer { try? FileManager.default.removeItem(at: directory) }
        func launch() -> GlassController {
            GlassController(settingsFile: SettingsFile(directory: directory)) { BoardSession(directory: directory) }
        }
        launch().style = .frosted
        #expect(launch().style == .frosted)
    }

    @Test func unreadableSettingsFallBackToTheDefaults() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data(#"{"glass":"stained"}"#.utf8).write(to: directory.appendingPathComponent("settings.json"))
        #expect(SettingsFile(directory: directory).load() == Settings())
    }

    /// A folder where the file should be can't be read as data at all, unlike a file with a bad value.
    @Test func settingsThatCantBeReadFallBackToTheDefaults() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(
            at: directory.appendingPathComponent("settings.json"), withIntermediateDirectories: true
        )
        #expect(SettingsFile(directory: directory).load() == Settings())
    }
}
