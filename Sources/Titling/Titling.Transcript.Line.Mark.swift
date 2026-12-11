public import Picture

extension Titling.Transcript.Line {
    @frozen public enum Mark: Sendable, Hashable {
        case prompt(Swift.String)

        case label(Swift.String, Picture.Color)

        case plain
    }
}
