public import Picture

extension Titling.Counter {
    @frozen public struct Style {
        public var ink: Picture.Ink

        public var figures: Typesetting.Figures

        public init(ink: Picture.Ink, figures: Typesetting.Figures = .tabular) {
            self.ink = ink
            self.figures = figures
        }
    }
}

extension Titling.Counter.Style: Swift.Equatable {}
extension Titling.Counter.Style: Swift.Hashable {}
