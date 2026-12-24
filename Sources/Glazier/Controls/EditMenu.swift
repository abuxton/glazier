import AppKit

/// An app with no Dock icon shows no menu bar, but its main menu still gives the glass its edit shortcuts.
@MainActor
enum EditMenu {
    static func makeMainMenu() -> NSMenu {
        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Undo", action: #selector(GlassController.undoBoard), keyEquivalent: "z")
        edit.addItem(withTitle: "Redo", action: #selector(GlassController.redoBoard), keyEquivalent: "Z")
        edit.addItem(withTitle: "Copy", action: #selector(GlassController.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(GlassController.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(GlassController.selectAll(_:)), keyEquivalent: "a")

        let editItem = NSMenuItem()
        editItem.submenu = edit
        let main = NSMenu()
        main.addItem(editItem)
        return main
    }
}
