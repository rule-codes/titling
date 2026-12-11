public import Picture

extension Titling.Readout {
    @frozen public struct Moment: Sendable, Hashable {
        public var count: Cardinal

        public var shown: Double

        public var heat: Double

        public var finished: Double

        public var flash: Double

        public var light: Double

        public init(count: Cardinal, shown: Double = 1, heat: Double = 0, finished: Double = 0, flash: Double = 0, light: Double = 1) {
            self.count = count
            self.shown = shown
            self.heat = heat
            self.finished = finished
            self.flash = flash
            self.light = light
        }
    }
}

extension Titling.Readout.Moment {
    public static let hidden = Self(count: .zero, shown: 0)

    public static func resting(_ count: Cardinal) -> Self {
        Self(count: count)
    }
}
