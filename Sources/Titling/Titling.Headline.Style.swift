public import Picture

extension Titling.Headline {
    @frozen public struct Style {
        public var ink: Picture.Ink

        public var second: Picture.Color

        public var measure: Double

        public var pitch: Double

        public var rise: Double

        public var slot: Titling.Slot

        public var span: Double

        public init(
            ink: Picture.Ink,
            second: Picture.Color,
            measure: Double,
            pitch: Double,
            rise: Double,
            slot: Titling.Slot,
            span: Double
        ) {
            self.ink = ink
            self.second = second
            self.measure = measure
            self.pitch = pitch
            self.rise = rise
            self.slot = slot
            self.span = span
        }
    }
}

extension Titling.Headline.Style: Swift.Equatable {}
extension Titling.Headline.Style: Swift.Hashable {}
