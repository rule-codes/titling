public import Picture

extension Titling {
    @frozen public struct Marquee {
        public let lines: [Swift.String]
        public var frame: Picture.Plane.Rectangle
        public let style: Style
        let texts: [Typesetting.Text]
        let cap: Double

        public init(_ lines: [Swift.String], in frame: Picture.Plane.Rectangle, style: Style) throws(Typesetting.Error) {
            self.lines = lines
            self.frame = frame
            self.style = style
            var texts: [Typesetting.Text] = []
            for line in lines {
                texts.append(try style.ink.text(line))
            }
            self.texts = texts
            self.cap = try Typesetting.Metrics(font: style.ink.font, size: style.ink.size).cap
        }
    }
}

extension Titling.Marquee {
    public var rows: Cardinal {
        let tall = frame.ury.underlying - frame.lly.underlying
        guard !lines.isEmpty, style.pitch > 0, tall > 0 else { return .zero }
        return Cardinal(UInt((tall / style.pitch).rounded(.up)))
    }

    func set(row: Ordinal) -> Typesetting.Text {
        texts[Int(bitPattern: row) % texts.count]
    }

    public func unit(row: Ordinal) -> Double {
        set(row: row).width + style.gap
    }

    public func offset(row: Ordinal, travel: Double) -> Double {
        let unit = unit(row: row)
        let index = Int(bitPattern: row)
        let own = travel + (style.starts.isEmpty ? 0 : style.starts[index % style.starts.count])
        guard unit > 0, own.isFinite else { return 0 }
        let moved = index % 2 == 0 ? own : -own
        let wrapped = moved - (moved / unit).rounded(.down) * unit
        return wrapped < unit ? wrapped : 0
    }
}

extension Titling.Marquee: Swift.Equatable {}
extension Titling.Marquee: Swift.Hashable {}
