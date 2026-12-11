extension Titling.Counter {
    @frozen public struct Moment: Sendable, Hashable {
        public var reading: Swift.String

        public var shown: Double

        public init(_ reading: Swift.String, shown: Double = 1) {
            self.reading = reading
            self.shown = shown
        }
    }
}

extension Titling.Counter.Moment {
    public static let hidden = Self("", shown: 0)

    public static func resting(_ reading: Swift.String) -> Self {
        Self(reading)
    }
}
