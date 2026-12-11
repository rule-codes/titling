public import Picture

extension Titling.Title {
    @frozen public struct Letter: Sendable, Hashable {
        public var glyph: Typesetting.Glyph
        public var transform: Picture.Transform
        public var color: Picture.Color
        public var opacity: Double

        public init(glyph: Typesetting.Glyph, transform: Picture.Transform, color: Picture.Color, opacity: Double) {
            self.glyph = glyph
            self.transform = transform
            self.color = color
            self.opacity = opacity
        }
    }
}

extension Titling.Title.Letter {
    public var path: Picture.Plane.Path {
        Picture.Plane.Path(glyph.path).transformed(by: transform)
    }
}
