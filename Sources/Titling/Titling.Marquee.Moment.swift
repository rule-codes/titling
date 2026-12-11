public import Picture

extension Titling.Marquee {
    @frozen public struct Moment: Sendable, Hashable {
        public var travel: Double
        public var rows: [Double]

        public init(travel: Double, rows: [Double]) {
            self.travel = travel
            self.rows = rows
        }
    }
}

extension Titling.Marquee.Moment {
    public static let hidden = Self(travel: 0, rows: [])

    public static func resting(_ rows: Cardinal) -> Self {
        Self(travel: 0, rows: Swift.Array(repeating: 1, count: Int(clamping: rows)))
    }
}
