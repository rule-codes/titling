public import Picture
import Product_Macro

extension Titling.Marquee {
    @Memberwise
    @frozen public struct Style {
        public var ink: Picture.Ink

        public var faces: [Face]
        public var pitch: Double
        public var gap: Double

        public var rise: Double? = nil

        public var slot: Titling.Slot? = nil

        public var starts: [Double] = []
    }
}

extension Titling.Marquee.Style: Swift.Equatable {}
extension Titling.Marquee.Style: Swift.Hashable {}
