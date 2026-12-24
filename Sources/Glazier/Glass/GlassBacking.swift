import AppKit

/// The sheet behind the drawing: what makes the glass clear or frosted.
@MainActor
enum GlassBacking {
    /// With Reduce Transparency on, macOS paints its own glass a solid colour. The owner asked this glass
    /// to be see-through, so frosting is then a milky sheet of our own, which can't blur what is behind it.
    static func make(_ style: GlassStyle, reducesTransparency: Bool) -> NSView {
        switch (style, reducesTransparency) {
        case (.clear, _):
            // The system's clear glass softens what is behind it, so clear glass here is a bare tint.
            return sheet(NSColor(srgbRed: 0.94, green: 0.98, blue: 1, alpha: 0.035))
        case (.frosted, true):
            let milky = sheet(NSColor(srgbRed: 0.95, green: 0.97, blue: 0.99, alpha: 0.72))
            if let grain { milky.layer?.addSublayer(grain) }
            return milky
        case (.frosted, false):
            let glass = NSGlassEffectView()
            glass.cornerRadius = GlassEdge.cornerRadius
            return glass
        }
    }

    private static func sheet(_ color: NSColor) -> NSView {
        let view = NSView()
        view.wantsLayer = true
        view.layer?.backgroundColor = color.cgColor
        return view
    }

    /// Fine speckle, like etched glass. One small tile, repeated.
    private static var grain: CALayer? {
        let side = 96
        var pixels = [UInt8](repeating: 0, count: side * side * 2)
        for pixel in 0..<(side * side) {
            let alpha = UInt8.random(in: 0...16)
            pixels[pixel * 2] = Bool.random() ? alpha : 0
            pixels[pixel * 2 + 1] = alpha
        }
        guard let data = CGDataProvider(data: Data(pixels) as CFData), let tile = CGImage(
            width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 16, bytesPerRow: side * 2,
            space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: data, decode: nil, shouldInterpolate: false, intent: .defaultIntent
        ) else { return nil }
        let layer = CALayer()
        layer.backgroundColor = NSColor(patternImage: NSImage(cgImage: tile, size: NSSize(width: side, height: side))).cgColor
        layer.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
        layer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        return layer
    }
}
