public import Picture

extension Titling.Subtitle {
    /// A word as it was set: its text at the size its line was set at, the left end of its baseline, and
    /// which line it belongs to and where in that line it stands, counted from zero.
    public struct Word: Sendable {
        public let text: Typesetting.Text
        public let x: Double
        public let baseline: Double
        public let size: Double
        public let line: Int
        public let index: Int
    }
}
