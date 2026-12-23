public import Picture
import Standard_Library_Extensions

extension Titling {
    @frozen public struct Title {
        public let runs: [Swift.String]

        public var place: Picture.Plane.Point<2>
        public var anchor: Direction::Direction.Horizontal.Alignment
        public let style: Style

        public let text: Typesetting.Text

        let cap: Double

        let looks: [Int]

        public init(
            _ runs: [Swift.String],
            at place: Picture.Plane.Point<2>,
            anchor: Direction::Direction.Horizontal.Alignment,
            style: Style
        ) throws(Typesetting.Error) {
            self.runs = runs
            self.place = place
            self.anchor = anchor
            self.style = style
            self.text = try style.ink.text(runs.joined())
            self.cap = try Typesetting.Metrics(font: style.ink.font, size: style.ink.size).cap
            var looks: [Int] = []
            for (run, words) in runs.enumerated() {
                looks += Swift.Array(repeating: style.runs.isEmpty ? 0 : run % style.runs.count, count: Int(bitPattern: Typesetting.Text.length(of: words)))
            }
            self.looks = looks
        }
    }
}

extension Titling.Title {
    public func letters(at moment: Moment) -> [Letter] {
        guard !style.runs.isEmpty else { return [] }
        let start = place[0] - anchor.indent(of: 0, in: text.width, direction: .leftToRight)
        let baseline = place[1]
        var letters: [Letter] = []
        for (position, (glyph, entered)) in zip(text.glyphs, moment.letters).enumerated() where entered > 0 {
            guard let box = glyph.path.boundingBox else { continue }
            let look = style.runs[looks.isEmpty ? 0 : looks[Swift.min(position, looks.endIndex - 1)]]
            let middle = (x: (box.llx.underlying + box.urx.underlying) / 2, y: -cap / 2)
            let due = 1 - entered
            let transform = Picture.Transform.translation(x: start + middle.x, y: baseline + middle.y + due * look.rise * style.ink.size)
                .multiplied(by: .scale(Swift.max(1 + look.grow * due, 0), about: Picture.Plane.Point<2>([0.0, 0.0])))
                .multiplied(by: .translation(x: -middle.x, y: -middle.y))
            let opacity = Swift.max(look.fade * entered, look.floor).clamped(to: 0...1)
            letters.append(Letter(glyph: glyph, transform: transform, color: look.color ?? style.ink.color, opacity: opacity))
        }
        return letters
    }
}

extension Titling.Title: Swift.Equatable {}
extension Titling.Title: Swift.Hashable {}
