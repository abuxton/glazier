import CoreGraphics

/// Where the glass sits on a display, held as fractions so that it fits displays of other sizes.
struct DisplayPlacement: Equatable, Sendable {
    static let minimumSize = CGSize(width: 320, height: 240)

    let display: Display
    private let fraction: CGRect

    init(frame: CGRect, on display: Display) {
        let area = display.visibleFrame
        self.display = display
        fraction = CGRect(
            x: (frame.minX - area.minX) / area.width,
            y: (frame.minY - area.minY) / area.height,
            width: frame.width / area.width,
            height: frame.height / area.height
        )
    }

    /// The matching frame on `target`, kept fully inside its visible area.
    func frame(on target: Display) -> CGRect {
        let area = target.visibleFrame
        let width = min(max(fraction.width * area.width, Self.minimumSize.width), area.width)
        let height = min(max(fraction.height * area.height, Self.minimumSize.height), area.height)
        let x = min(max(area.minX + fraction.minX * area.width, area.minX), area.maxX - width)
        let y = min(max(area.minY + fraction.minY * area.height, area.minY), area.maxY - height)
        return CGRect(x: x, y: y, width: width, height: height)
    }
}
