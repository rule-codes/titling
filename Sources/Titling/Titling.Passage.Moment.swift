public import Picture

extension Titling.Passage {
    /// A passage at an instant: how much of it shows, 0 to 1; how far each mark has been drawn, in the order
    /// of the marks, 0 to 1, a mark without a share not drawn; and how much of the source shows, 0 to 1.
    public struct Moment: Sendable, Hashable {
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
    /// Nothing of the passage.
    public static let hidden = Self(shown: 0, source: 0)

    /// The whole passage and its source, the first marks drawn in full.
    public static func resting(_ marks: Cardinal) -> Self {
        Self(marks: Swift.Array(repeating: 1, count: Int(clamping: marks)))
    }
}
