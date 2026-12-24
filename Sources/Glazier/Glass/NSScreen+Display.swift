import AppKit

extension NSScreen {
    var display: Display? {
        let key = NSDeviceDescriptionKey("NSScreenNumber")
        guard let id = deviceDescription[key] as? CGDirectDisplayID else { return nil }
        return Display(id: id, visibleFrame: visibleFrame)
    }

    static var displays: [Display] { screens.compactMap(\.display) }
}
