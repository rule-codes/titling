extension Titling {
    @frozen public struct Slot: Sendable, Hashable {
        public var above: Double

        public var below: Double

        public init(above: Double, below: Double) {
            self.above = above
            self.below = below
        }
    }
}

extension Titling.Slot {
    public func span(baseline: Double, size: Double) -> (top: Double, bottom: Double) {
        (baseline - above * size, baseline + below * size)
    }
}
