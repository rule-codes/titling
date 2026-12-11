extension Titling.Headline {
    @frozen public struct Line: Sendable, Hashable {
        public var text: Swift.String
        public var offset: Double

        public init(_ text: Swift.String, offset: Double = 0) {
            self.text = text
            self.offset = offset
        }
    }
}
