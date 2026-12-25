public import Picture
import Product_Macro

extension Titling.Caption {
    @Memberwise
    @frozen public struct Style {
        public var transcript: Titling.Transcript.Style

        public var plate: Picture.Plate

        public var ascent: Double

        public var descent: Double

        public var horizontal: Double

        public var vertical: Double

        public var rise: Double
    }
}

extension Titling.Caption.Style: Swift.Equatable {}
extension Titling.Caption.Style: Swift.Hashable {}
