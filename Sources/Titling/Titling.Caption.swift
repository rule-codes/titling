public import Picture

extension Titling {
    @frozen public struct Caption: Sendable {
        public let line: Transcript.Line
        public var place: Picture.Plane.Point<2>
        public var anchor: Direction::Direction.Horizontal.Alignment
        public let style: Style
        let set: Transcript

        public init(
            _ line: Transcript.Line,
            at place: Picture.Plane.Point<2>,
            anchor: Direction::Direction.Horizontal.Alignment,
            style: Style
        ) throws(Typesetting.Error) {
            self.line = line
            self.place = place
            self.anchor = anchor
            self.style = style
            self.set = try Transcript([line], at: Picture.Plane.Point<2>([0, 0]), style: style.transcript)
        }
    }
}

extension Titling.Caption {
    public var transcript: Titling.Transcript {
        var placed = set
        let rows = Double(Int(clamping: set.rows))
        placed.place = Picture.Plane.Point<2>([place[0] - anchor.indent(of: 0, in: set.width, direction: .leftToRight), place[1] - Swift.max(rows - 1, 0) * style.transcript.leading])
        return placed
    }

    public var plate: Picture.Plane.Rectangle {
        let set = transcript
        let rows = Double(Int(clamping: set.rows))
        let last = set.place[1] + Swift.max(rows - 1, 0) * style.transcript.leading
        return Picture.Plane.Rectangle(
            llx: .quantized(set.place[0] - style.horizontal),
            lly: .quantized(set.place[1] - style.ascent - style.vertical),
            urx: .quantized(set.place[0] + set.width + style.horizontal),
            ury: .quantized(last + style.descent + style.vertical)
        )
    }
}
