public import Picture

extension Titling.Transcript {
    @frozen public struct Style {
        public var typed: Picture.Ink

        public var said: Picture.Ink

        public var mark: Picture.Ink

        public var leading: Double

        public var caret: Caret

        public var columns: Cardinal?

        public init(
            typed: Picture.Ink,
            said: Picture.Ink,
            mark: Picture.Ink,
            leading: Double,
            caret: Caret,
            columns: Cardinal?
        ) {
            self.typed = typed
            self.said = said
            self.mark = mark
            self.leading = leading
            self.caret = caret
            self.columns = columns
        }
    }
}

extension Titling.Transcript.Style {
    public var advance: Double {
        get throws(Typesetting.Error) { try typed.cell }
    }
}

extension Titling.Transcript.Style: Swift.Equatable {}
extension Titling.Transcript.Style: Swift.Hashable {}
