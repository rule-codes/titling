public import Picture

extension Titling.Subtitle {
    /// A subtitle's look: its ink, whose font, size and colour set and fill every word; the measure a row
    /// may take; the distance between baselines as a multiple of a line's size; how many rows a line may
    /// take and the least share of the ink's size it is set at to fit them; the opacity of a word in full;
    /// how far below its place a word stands and how blurred it is before it has come in; how the words are
    /// blended with what is under them; how far above its baseline a word's ink may reach, as a share of its
    /// size, and how far below it, likewise; and the band laid under the words, made from the highest point
    /// they reach.
    public struct Style: Sendable {
        public var ink: Picture.Ink

        public var measure: Double

        public var leading: Double

        public var rows: Cardinal

        public var least: Double

        public var opacity: Double

        /// How far below its baseline a word stands before it has come in, as a share of its size.
        public var rise: Double

        /// The blur of a word in full, and the blur it adds before it has come in.
        public var blur: (whole: Double, coming: Double)

        public var blend: W3C.Compositing.BlendMode

        public var ascent: Double

        /// How far below its baseline a word's ink may reach, as a share of its size.
        public var descent: Double

        /// What is laid under the words, from the highest point they reach; nil for nothing.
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
