public import Picture

extension Titling.Passage {
    @frozen public struct Moment: Sendable, Hashable {
        public var shown: Double

        public var marks: [Double]

        public var source: Double

        public init(shown: Double = 1, marks: [Double] = [], source: Double = 1) {
            self.shown = shown
            self.marks = marks
            self.source = source
        }
    }
}

extension Titling.Passage.Moment {
    public static let hidden = Self(shown: 0, source: 0)

    public static func resting(_ marks: Cardinal) -> Self {
        Self(marks: Swift.Array(repeating: 1, count: Int(clamping: marks)))
    }
}
