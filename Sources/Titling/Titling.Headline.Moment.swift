public import Picture

extension Titling.Headline {
    @frozen public struct Moment: Sendable, Hashable {
        public var lines: [Line.Moment]
        public var opened: Double

        public init(_ lines: [Line.Moment], opened: Double = 1) {
            self.lines = lines
            self.opened = opened
        }
    }
}

extension Titling.Headline.Moment {
    public static let hidden = Self([])

    public static func resting(_ lines: Cardinal) -> Self {
        Self(Swift.Array(repeating: .resting, count: Int(clamping: lines)))
    }
}
