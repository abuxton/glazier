import AppKit
import Carbon.HIToolbox
import os

/// Wires the parts together and saves on the way out.
@MainActor
final class AppController: NSObject, NSApplicationDelegate {
    private let glass = GlassController(settingsFile: SettingsFile(directory: BoardLocation.directory)) {
        BoardSession(directory: BoardLocation.directory)
    }
    private var statusMenu: StatusMenu?
    private var hotKey: HotKey?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = EditMenu.makeMainMenu()
        statusMenu = StatusMenu(glass: glass)
        hotKey = HotKey(keyCode: kVK_ANSI_G, modifiers: optionKey | shiftKey) { [glass] in glass.toggle() }
        if hotKey == nil {
            Logger(subsystem: "Glazier", category: "shortcut").error("Option+Shift+G is taken by another app")
        }
        if !CommandLine.arguments.contains("--hidden") {
            glass.show()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        glass.save()
    }
}
