extension Titling.Headline.Line {
    @frozen public struct Moment: Sendable, Hashable {
        public var risen: Double
        public var gone: Double
        public var drift: Double

        public init(risen: Double, gone: Double = 0, drift: Double = 0) {
            self.risen = risen
            self.gone = gone
            self.drift = drift
        }
    }
}

extension Titling.Headline.Line.Moment {
    public static let hidden = Self(risen: 0)

    public static let resting = Self(risen: 1)
}
