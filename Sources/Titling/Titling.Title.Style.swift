public import Picture

extension Titling.Title {
    /// A title's look: its ink, whose font, size and tracking set the line and whose colour a run without
    /// one takes, and the look of each run, taken in turn.
    public struct Style: Sendable {
        public var ink: Picture.Ink

        public var runs: [Run]

        public init(ink: Picture.Ink, runs: [Run]) {
            self.ink = ink
            self.runs = runs
        }
    }
}
