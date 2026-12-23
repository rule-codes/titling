public import Picture

extension Titling.Marquee {
    @frozen public struct Style {
        public var ink: Picture.Ink

        public var faces: [Face]
        public var pitch: Double
        public var gap: Double

        public var rise: Double?

        public var slot: Titling.Slot?

        public var starts: [Double]

        public init(
            ink: Picture.Ink,
            faces: [Face],
            pitch: Double,
            gap: Double,
            rise: Double? = nil,
            slot: Titling.Slot? = nil,
            starts: [Double] = []
        ) {
            self.ink = ink
            self.faces = faces
            self.pitch = pitch
            self.gap = gap
            self.rise = rise
            self.slot = slot
            self.starts = starts
        }
    }
}

extension Titling.Marquee.Style: Swift.Equatable {}
extension Titling.Marquee.Style: Swift.Hashable {}
