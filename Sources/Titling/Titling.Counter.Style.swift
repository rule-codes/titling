public import Picture

extension Titling.Counter {
    /// A counter's look: the ink it is set in, and how its figures are set.
    public struct Style: Sendable {
        public var ink: Picture.Ink

        /// Tabular by default, so every digit takes one advance; `.cells` with a share for punctuation keeps a
        /// colon or a point among them in a cell of its own as well.
        public var figures: Typesetting.Figures

        public init(ink: Picture.Ink, figures: Typesetting.Figures = .tabular) {
            self.ink = ink
            self.figures = figures
        }
    }
}
