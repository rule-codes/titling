extension Titling.Readout.Style {
    @frozen public struct Heat: Sendable, Hashable {
        public var edge: Double
        public var glow: Double

        public init(edge: Double, glow: Double) {
            self.edge = edge
            self.glow = glow
        }
    }
}
