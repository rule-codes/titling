public import Picture
import Product_Macro

extension Titling.Passage {
    @Memberwise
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
    }
}

extension Titling.Passage.Style: Swift.Equatable {}
extension Titling.Passage.Style: Swift.Hashable {}
