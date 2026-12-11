extension Titling.Caption {
    @frozen public struct Moment: Sendable, Hashable {
        public var shown: Double
        public var risen: Double
        public var line: Titling.Transcript.Line.Moment

        public init(shown: Double, risen: Double = 1, line: Titling.Transcript.Line.Moment = .resting) {
            self.shown = shown
            self.risen = risen
            self.line = line
        }
    }
}

extension Titling.Caption.Moment {
    public static let hidden = Self(shown: 0, risen: 0, line: .hidden)

    public static let resting = Self(shown: 1)
}
