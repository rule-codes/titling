public import Picture

extension Titling.Subtitle {
    @frozen public struct Moment: Sendable, Hashable {
        public var words: [Double]

        public var band: Double

        public init(_ words: [Double], band: Double = 1) {
            self.words = words
            self.band = band
        }
    }
}

extension Titling.Subtitle.Moment {
    public static let hidden = Self([], band: 0)

    public static func resting(_ words: Cardinal) -> Self {
        Self(Swift.Array(repeating: 1, count: Int(clamping: words)))
    }
}
