public import Picture

extension Titling.Transcript {
    @frozen public struct Moment: Sendable, Hashable {
        public var lines: [Line.Moment]

        public init(_ lines: [Line.Moment]) {
            self.lines = lines
        }
    }
}

extension Titling.Transcript.Moment {
    public static let hidden = Self([])

    public static func resting(_ lines: Cardinal) -> Self {
        Self(Swift.Array(repeating: .resting, count: Int(clamping: lines)))
    }
}
