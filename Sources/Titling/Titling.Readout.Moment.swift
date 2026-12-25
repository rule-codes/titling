public import Picture
import Product_Macro

extension Titling.Readout {
    @Memberwise
    @frozen public struct Moment: Hashable {
        public var count: Cardinal

        public var shown: Double = 1

        public var heat: Double = 0

        public var finished: Double = 0

        public var flash: Double = 0

        public var light: Double = 1
    }
}

extension Titling.Readout.Moment {
    public static let hidden = Self(count: .zero, shown: 0)

    public static func resting(_ count: Cardinal) -> Self {
        Self(count: count)
    }
}
