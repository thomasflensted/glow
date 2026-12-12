public enum ControlTarget: Hashable, Sendable {
    case light(String)
    case group(String)

    var path: String {
        switch self {
        case .light(let id): "clip/v2/resource/light/\(id)"
        case .group(let id): "clip/v2/resource/grouped_light/\(id)"
        }
    }

    /// Hue asks for at most ~10 commands a second per light and fewer for groups, which broadcast to every light.
    var minimumInterval: Duration {
        switch self {
        case .light: .milliseconds(100)
        case .group: .milliseconds(500)
        }
    }
}
