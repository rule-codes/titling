public import Picture

extension Titling.Transcript.Style {
    @frozen public struct Caret: Sendable, Hashable {
        public var color: Picture.Color
        public var left: Double
        public var right: Double
        public var top: Double
        public var bottom: Double
        public var radius: Double

        public var glow: Picture.Glow?

        public init(
            color: Picture.Color,
            left: Double,
            right: Double,
            top: Double,
            bottom: Double,
            radius: Double,
            glow: Picture.Glow?
        ) {
            self.color = color
            self.left = left
            self.right = right
            self.top = top
            self.bottom = bottom
            self.radius = radius
            self.glow = glow
        }
    }
}
