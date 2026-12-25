public import Picture
import Product_Macro

extension Titling.Title.Style {
    @Memberwise
    @frozen public struct Run: Hashable {
        public var color: Picture.Color? = nil
        public var rise: Double
        public var grow: Double
        public var fade: Double
        public var floor: Double = 0
    }
}
