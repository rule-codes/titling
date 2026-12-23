public import Picture

extension Titling.Passage {
    @frozen public struct Style {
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

extension Titling.Passage.Style: Swift.Equatable {}
extension Titling.Passage.Style: Swift.Hashable {}
