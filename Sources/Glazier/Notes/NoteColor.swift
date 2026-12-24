import NodaCore

enum NoteColor: String, CaseIterable, Sendable {
    case yellow, orange, pink, violet, blue, green, white

    var color: CanvasColor {
        switch self {
        case .yellow: CanvasColor(hex: "#FFE562")
        case .orange: CanvasColor(hex: "#FFC078")
        case .pink: CanvasColor(hex: "#FFA3C7")
        case .violet: CanvasColor(hex: "#CDB8FF")
        case .blue: CanvasColor(hex: "#9BD5FF")
        case .green: CanvasColor(hex: "#AEEF9E")
        case .white: CanvasColor(hex: "#FBFBF8")
        }
    }

    var title: String { rawValue.capitalized }
}
