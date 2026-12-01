public import Picture
import Standard_Library_Extensions

extension Titling.Transcript {
    /// One row of a line as it is set: how many of the line's glyphs come before it, its words set in the
    /// line's ink, and each glyph's outline where the row sets it.
    public struct Row: Sendable {
        public let start: Int
        public let text: Typesetting.Text
        public let paths: [Picture.Plane.Path]

        public init(start: Cardinal, text: Typesetting.Text) {
            self.start = Int(bitPattern: start)
            self.text = text
            self.paths = text.glyphs.map { Picture.Plane.Path($0.path) }
        }
    }
}

extension Titling.Transcript.Row {
    /// How many of the row's glyphs stand when a number of the line's glyphs do.
    public func standing(_ count: Cardinal) -> Cardinal {
        Cardinal(UInt((Int(bitPattern: count) - start).clamped(to: 0...paths.count)))
    }

    /// The outline of the row's first glyphs: its text's path when all of them stand.
    public func path(standing count: Cardinal) -> Picture.Plane.Path {
        let count = Int(bitPattern: count)
        return count >= paths.count ? Picture.Plane.Path(text.path) : Picture.Plane.Path(subpaths: paths.prefix(count).flatMap(\.subpaths))
    }
}
