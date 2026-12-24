import CoreGraphics

/// A screen, reduced to what placing the glass needs.
struct Display: Equatable, Sendable {
    let id: CGDirectDisplayID
    let visibleFrame: CGRect

    /// The display after `id`, wrapping round. Gives the first one if `id` is no longer connected.
    static func next(after id: CGDirectDisplayID, in displays: [Display]) -> Display? {
        guard let index = displays.firstIndex(where: { $0.id == id }) else { return displays.first }
        return displays[(index + 1) % displays.count]
    }
}
