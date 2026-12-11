public import Picture

extension Titling.Readout.Style {
    @frozen public struct Bar: Sendable, Hashable {
        public var top: Double
        public var height: Double
        public var track: Picture.Color

        public init(top: Double, height: Double, track: Picture.Color) {
            self.top = top
            self.height = height
            self.track = track
        }
    }
}
