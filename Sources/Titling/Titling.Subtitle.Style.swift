public import Picture

extension Titling.Subtitle {
    @frozen public struct Style: Sendable {
        public var ink: Picture.Ink

        public var measure: Double

        public var leading: Double

        public var rows: Cardinal

        public var least: Double

        public var opacity: Double

        public var rise: Double

        public var blur: (whole: Double, coming: Double)

        public var blend: W3C.Compositing.BlendMode

        public var ascent: Double

        public var descent: Double

        public var band: (@Sendable (_ top: Double) -> Picture.Element?)?

        public init(
            ink: Picture.Ink,
            measure: Double,
            leading: Double,
            rows: Cardinal,
            least: Double,
            opacity: Double,
            rise: Double,
            blur: (whole: Double, coming: Double),
            blend: W3C.Compositing.BlendMode,
            ascent: Double,
            descent: Double = 0.25,
            band: (@Sendable (_ top: Double) -> Picture.Element?)?
        ) {
            self.ink = ink
            self.measure = measure
            self.leading = leading
            self.rows = rows
            self.least = least
            self.opacity = opacity
            self.rise = rise
            self.blur = blur
            self.blend = blend
            self.ascent = ascent
            self.descent = descent
            self.band = band
        }
    }
}
