public import Picture

extension Titling.Title {
    @frozen public struct Style {
        public var ink: Picture.Ink

        public var runs: [Run]

        public init(ink: Picture.Ink, runs: [Run]) {
            self.ink = ink
            self.runs = runs
        }
    }
}

extension Titling.Title.Style: Swift.Equatable {}
extension Titling.Title.Style: Swift.Hashable {}
