public import Picture

extension Titling.Caption {
    @frozen public struct Style {
        public var transcript: Titling.Transcript.Style

        public var plate: Picture.Plate

        public var ascent: Double

        public var descent: Double

        public var horizontal: Double

        public var vertical: Double

        public var rise: Double

        public init(
            transcript: Titling.Transcript.Style,
            plate: Picture.Plate,
            ascent: Double,
            descent: Double,
            horizontal: Double,
            vertical: Double,
            rise: Double
        ) {
            self.transcript = transcript
            self.plate = plate
            self.ascent = ascent
            self.descent = descent
            self.horizontal = horizontal
            self.vertical = vertical
            self.rise = rise
        }
    }
}

extension Titling.Caption.Style: Swift.Equatable {}
extension Titling.Caption.Style: Swift.Hashable {}
