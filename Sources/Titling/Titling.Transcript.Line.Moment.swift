public import Timeline

extension Titling.Transcript.Line {
    @frozen public struct Moment: Hashable {
        public var shown: Double

        public var marked: Double

        public var typed: Double

        public var caret: Double

        public init(shown: Double = 1, marked: Double = 1, typed: Double = 1, caret: Double = 0) {
            self.shown = shown
            self.marked = marked
            self.typed = typed
            self.caret = caret
        }
    }
}

extension Titling.Transcript.Line.Moment {
    public static let hidden = Self(shown: 0, marked: 0, typed: 0, caret: 0)

    public static let resting = Self()
}

extension Titling.Transcript.Line.Moment {
    public init(_ typing: Titling.Typing, at instant: Rational, blink: Rational) {
        self.init(typed: typing.share(at: instant), caret: typing.lit(at: instant, blink: blink) ? 1 : 0)
    }
}
