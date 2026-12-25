public import Picture
import Product_Macro

extension Titling.Headline {
    @Memberwise
    @frozen public struct Style {
        public var ink: Picture.Ink

        public var second: Picture.Color

        public var measure: Double

        public var pitch: Double

        public var rise: Double

        public var slot: Titling.Slot

        public var span: Double
    }
}

extension Titling.Headline.Style: Swift.Equatable {}
extension Titling.Headline.Style: Swift.Hashable {}
