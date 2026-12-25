/// How much of the desktop shows through the glass.
enum GlassStyle: String, Codable, CaseIterable, Sendable {
    case clear
    case frosted

    var title: String {
        switch self {
        case .clear: "Clear"
        case .frosted: "Frosted"
        }
    }
}
