public import Picture

extension Titling.Title.Style {
    @frozen public struct Run: Sendable, Hashable {
        public var color: Picture.Color?
        public var rise: Double
        public var grow: Double
        public var fade: Double
        public var floor: Double

        public init(color: Picture.Color? = nil, rise: Double, grow: Double, fade: Double, floor: Double = 0) {
            self.color = color
            self.rise = rise
            self.grow = grow
            self.fade = fade
            self.floor = floor
        }
    }
}
