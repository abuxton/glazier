import AppKit

/// The menu bar icon and its menu.
@MainActor
final class StatusMenu: NSObject, NSMenuDelegate {
    private let glass: GlassController
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let toggleItem = NSMenuItem(title: "", action: #selector(toggleGlass), keyEquivalent: "g")
    private let drawItem = NSMenuItem(title: "Draw", action: #selector(toggleDrawing), keyEquivalent: "")
    private let moveItem = NSMenuItem(title: "Move to Next Display", action: #selector(moveToNextDisplay), keyEquivalent: "")

    init(glass: GlassController) {
        self.glass = glass
        super.init()
        item.button?.image = NSImage(systemSymbolName: "square.on.square.dashed", accessibilityDescription: "Glazier")
        toggleItem.keyEquivalentModifierMask = [.option, .shift]

        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.delegate = self
        for entry in [toggleItem, drawItem, moveItem] {
            entry.target = self
            menu.addItem(entry)
        }
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit Glazier", action: #selector(NSApplication.terminate), keyEquivalent: ""))
        item.menu = menu
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        toggleItem.title = glass.isVisible ? "Hide Glass" : "Show Glass"
        drawItem.state = glass.isDrawing ? .on : .off
        moveItem.isEnabled = NSScreen.screens.count > 1
    }

    @objc private func toggleGlass() { glass.toggle() }
    @objc private func toggleDrawing() { glass.toggleDrawing() }
    @objc private func moveToNextDisplay() { glass.moveToNextDisplay() }
}
