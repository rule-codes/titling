public import Picture

extension Titling.Passage {
    /// A passage's look: its ink, whose font, size and colour set and fill every word; the colour a marked
    /// word takes; the measure a row may take; the distance between baselines as a multiple of the ink's size;
    /// the rule under a mark, its colour, its weight and how far below the baseline its top lies, both as
    /// shares of the ink's size; the source's ink; and how far below the last baseline the source's baseline
    /// lies, as a multiple of the ink's size.
    public struct Style: Sendable {
        public var ink: Picture.Ink

        public var second: Picture.Color

        public var measure: Double

        public var leading: Double

        public var rule: Picture.Color

        public var weight: Double

        public var drop: Double

        public var source: Picture.Ink

        public var gap: Double

        public init(
            ink: Picture.Ink,
            second: Picture.Color,
            measure: Double,
            leading: Double,
            rule: Picture.Color,
            weight: Double,
            drop: Double,
            source: Picture.Ink,
            gap: Double
        ) {
            self.ink = ink
            self.second = second
            self.measure = measure
            self.leading = leading
            self.rule = rule
            self.weight = weight
            self.drop = drop
            self.source = source
            self.gap = gap
        }
    }
}
