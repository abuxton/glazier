import AppKit

/// A borderless, resizable glass window that takes typing without bringing the app forward.
final class GlassPanel: NSPanel {
    /// - Parameter joinsAllSpaces: False keeps the glass on the desktop it was opened on.
    init(frame: CGRect, joinsAllSpaces: Bool) {
        super.init(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel, .resizable],
            backing: .buffered,
            defer: true
        )
        title = "Glazier"
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        // Set outright, so that clicks on see-through parts reach the glass and not the desktop.
        ignoresMouseEvents = false
        level = .floating
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        minSize = DisplayPlacement.minimumSize
        collectionBehavior = joinsAllSpaces ? [.canJoinAllSpaces, .fullScreenAuxiliary] : []
    }

    override var canBecomeKey: Bool { true }
}
