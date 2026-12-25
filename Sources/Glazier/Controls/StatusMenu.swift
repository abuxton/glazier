import AppKit

/// The menu bar icon and its menu.
@MainActor
final class StatusMenu: NSObject, NSMenuDelegate {
    private let glass: GlassController
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let toggleItem = NSMenuItem(title: "", action: #selector(toggleGlass), keyEquivalent: "g")
    private let drawItem = NSMenuItem(title: "Draw", action: #selector(toggleDrawing), keyEquivalent: "")
    private let noteItem = NSMenuItem(title: "Add Note", action: #selector(addNote), keyEquivalent: "")
    private let glassItem = NSMenuItem(title: "Glass", action: nil, keyEquivalent: "")
    private let moveItem = NSMenuItem(title: "Move to Next Display", action: #selector(moveToNextDisplay), keyEquivalent: "")

    init(glass: GlassController) {
        self.glass = glass
        super.init()
        item.button?.image = NSImage(systemSymbolName: "square.on.square.dashed", accessibilityDescription: "Glazier")
        toggleItem.keyEquivalentModifierMask = [.option, .shift]

        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.delegate = self
        for entry in [toggleItem, drawItem, noteItem, glassItem, moveItem] {
            entry.target = self
            menu.addItem(entry)
        }
        glassItem.submenu = makeGlassMenu()
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit Glazier", action: #selector(NSApplication.terminate), keyEquivalent: ""))
        item.menu = menu
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        toggleItem.title = glass.isVisible ? "Hide Glass" : "Show Glass"
        drawItem.state = glass.isDrawing ? .on : .off
        for entry in glassItem.submenu?.items ?? [] {
            entry.state = entry.representedObject as? String == glass.style.rawValue ? .on : .off
        }
        moveItem.isEnabled = NSScreen.screens.count > 1
    }

    private func makeGlassMenu() -> NSMenu {
        let menu = NSMenu(title: "Glass")
        for style in GlassStyle.allCases {
            let entry = NSMenuItem(title: style.title, action: #selector(chooseGlass), keyEquivalent: "")
            entry.target = self
            entry.representedObject = style.rawValue
            menu.addItem(entry)
        }
        return menu
    }

    @objc private func chooseGlass(_ sender: NSMenuItem) {
        guard let name = sender.representedObject as? String, let style = GlassStyle(rawValue: name) else { return }
        glass.style = style
    }

    @objc private func addNote() { glass.addNote() }
    @objc private func toggleGlass() { glass.toggle() }
    @objc private func toggleDrawing() { glass.toggleDrawing() }
    @objc private func moveToNextDisplay() { glass.moveToNextDisplay() }
}
