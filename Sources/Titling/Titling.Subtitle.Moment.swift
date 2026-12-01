public import Picture

extension Titling.Subtitle {
    /// A subtitle at an instant: how much of each of its words shows, in the order they were set, 0 to 1,
    /// a word without one hidden; and how much of its band shows.
    public struct Moment: Sendable, Hashable {
        public var words: [Double]

        public var band: Double

        public init(_ words: [Double], band: Double = 1) {
            self.words = words
            self.band = band
        }
    }
}

extension Titling.Subtitle.Moment {
    /// Nothing of the subtitle.
    public static let hidden = Self([], band: 0)

    /// The band and the first words, whole and in place.
    public static func resting(_ words: Cardinal) -> Self {
        Self(Swift.Array(repeating: 1, count: Int(clamping: words)))
    }
}
