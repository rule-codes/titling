public import Picture

extension Titling.Passage {
    /// A word as it was set: its text, the left end of its baseline, and the row it stands in, counted from
    /// zero.
    public struct Word: Sendable {
        public let text: Typesetting.Text
        public let x: Double
        public let baseline: Double
        public let row: Int
    }
}
