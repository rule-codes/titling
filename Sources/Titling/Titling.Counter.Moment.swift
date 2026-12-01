extension Titling.Counter {
    /// A counter at an instant: what it reads, written by the caller, and how far it has shown, 0 to 1.
    public struct Moment: Sendable, Hashable {
        public var reading: Swift.String

        public var shown: Double

        public init(_ reading: Swift.String, shown: Double = 1) {
            self.reading = reading
            self.shown = shown
        }
    }
}

extension Titling.Counter.Moment {
    /// Nothing of the counter.
    public static let hidden = Self("", shown: 0)

    /// The counter reading this, whole.
    public static func resting(_ reading: Swift.String) -> Self {
        Self(reading)
    }
}
