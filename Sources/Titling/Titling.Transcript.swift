public import Picture

extension Titling {
    @frozen public struct Transcript {
        public let lines: [Line]
        public var place: Picture.Plane.Point<2>
        public let style: Style
        public let advance: Double
        let settings: [Setting]

        public init(_ lines: [Line], at place: Picture.Plane.Point<2>, style: Style) throws(Typesetting.Error) {
            self.lines = lines
            self.place = place
            self.style = style
            self.advance = try style.advance
            var settings: [Setting] = []
            for line in lines {
                settings.append(try Setting(line, style: style))
            }
            self.settings = settings
        }
    }
}

extension Titling.Transcript {
    public var rows: Cardinal {
        Cardinal(UInt(settings.reduce(0) { $0 + $1.rows.count }))
    }

    public var width: Double {
        Double(settings.reduce(0) { Swift.max($0, $1.columns) }) * advance
    }

    var baselines: [Double] {
        let before = settings.reduce(into: [0]) { rows, setting in rows.append(rows[rows.endIndex - 1] + setting.rows.count) }
        return before.dropLast().map { place[1] + Double($0) * style.leading }
    }
}
