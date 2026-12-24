import NodaCore

/// The bright pens, in the order they appear on the toolbar.
enum PenColor: String, CaseIterable, Sendable {
    case red, orange, yellow, green, cyan, blue, violet, magenta, white

    var color: CanvasColor {
        switch self {
        case .red: CanvasColor(hex: "#FF2638")
        case .orange: CanvasColor(hex: "#FF7A00")
        case .yellow: CanvasColor(hex: "#FFD800")
        case .green: CanvasColor(hex: "#12DC4A")
        case .cyan: CanvasColor(hex: "#00D5FF")
        case .blue: CanvasColor(hex: "#1F6BFF")
        case .violet: CanvasColor(hex: "#8B3DFF")
        case .magenta: CanvasColor(hex: "#FF1FB0")
        case .white: CanvasColor(hex: "#FFFFFF")
        }
    }

    var title: String { rawValue.capitalized }
}
