public import Picture

extension Titling.Title {
    @frozen public struct Moment: Sendable, Hashable {
        public var letters: [Double]

        public init(_ letters: [Double]) {
            self.letters = letters
        }
    }
}

extension Titling.Title.Moment {
    public static let hidden = Self([])

    public static func resting(_ letters: Cardinal) -> Self {
        Self(Swift.Array(repeating: 1, count: Int(clamping: letters)))
    }
}
