import Formatter
public import Picture

extension Titling {
    @frozen public struct Readout: Sendable {
        public let label: Swift.String
        public let word: Swift.String
        public let total: Cardinal
        public var place: Picture.Plane.Point<2>
        public var anchor: Direction::Direction.Horizontal.Alignment
        public let style: Style
        let line: Typesetting.Text
        let opening: Typesetting.Text
        let closing: Typesetting.Text
        let counter: Titling.Counter

        public init(
            _ label: Swift.String,
            of word: Swift.String,
            total: Cardinal,
            at place: Picture.Plane.Point<2>,
            anchor: Direction::Direction.Horizontal.Alignment,
            style: Style
        ) throws(Typesetting.Error) {
            self.label = label
            self.word = word
            self.total = total
            self.place = place
            self.anchor = anchor
            self.style = style
            let ink = style.ink
            let figures = style.figures == .proportional ? .tabular : style.figures
            let zeros = Self.figures(of: .zero, total: total)
            let closing = word + Formatter.Number().format(Double(Int(clamping: total)))
            self.line = try ink.text(label + " " + zeros + " " + closing, figures: figures)
            self.opening = try ink.text(label, figures: figures)
            self.closing = try ink.text(closing, figures: figures)
            self.counter = try Titling.Counter(at: place, anchor: .leading, style: .init(ink: ink, figures: figures))
        }
    }
}

extension Titling.Readout {
    public func figures(of count: Cardinal) -> Swift.String {
        Self.figures(of: count, total: total)
    }

    static func figures(of count: Cardinal, total: Cardinal) -> Swift.String {
        let digits = Formatter.Number().format(Double(Int(clamping: total))).count
        return Formatter.Number(padding: Cardinal(UInt(digits))).format(Double(Int(clamping: Swift.min(count, total))))
    }

    func path(of count: Cardinal) -> Picture.Plane.Path {
        counter.path(of: figures(of: count))
    }

    public var plate: Picture.Plane.Rectangle {
        let wide = line.width + 2 * style.inset
        let left = place[0] - anchor.indent(of: 0, in: wide, direction: .leftToRight)
        let top = place[1]
        return Picture.Plane.Rectangle(llx: .quantized(left), lly: .quantized(top), urx: .quantized(left + wide), ury: .quantized(top + style.height))
    }

    public func transform(at moment: Moment) -> Picture.Transform {
        let plate = plate
        let (left, top) = (plate.llx.underlying, plate.lly.underlying)
        let middle = Picture.Plane.Point<2>([(left + plate.urx.underlying) / 2, (top + plate.ury.underlying) / 2])
        return Picture.Transform.scale(1 - style.grow + style.grow * moment.shown, about: middle)
    }

    public func share(of count: Cardinal) -> Double {
        let total = Double(Int(clamping: total))
        guard total > 0 else { return 1 }
        return Swift.min(Double(Int(clamping: count)) / total, 1)
    }
}
