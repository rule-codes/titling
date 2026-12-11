public import Picture

extension Titling {
    @frozen public struct Counter: Sendable {
        public let characters: Swift.String
        public var place: Picture.Plane.Point<2>
        public var anchor: Direction::Direction.Horizontal.Alignment
        public let style: Style
        let figures: [Unicode.Scalar: Figure]
        let tracked: Double

        public init(
            _ characters: Swift.String = "",
            at place: Picture.Plane.Point<2>,
            anchor: Direction::Direction.Horizontal.Alignment,
            style: Style
        ) throws(Typesetting.Error) {
            self.characters = characters
            self.place = place
            self.anchor = anchor
            self.style = style
            let figures = style.figures == .proportional ? .tabular : style.figures
            var set: [Unicode.Scalar: Figure] = [:]
            for glyph in try style.ink.text("0123456789" + characters, figures: figures).glyphs where set[glyph.scalar] == nil {
                set[glyph.scalar] = Figure(outline: Picture.Plane.Path(glyph.outline), advance: glyph.advance)
            }
            self.figures = set
            self.tracked = style.ink.tracking * style.ink.size
        }
    }
}

extension Titling.Counter {
    func laid(_ reading: Swift.String) -> [(start: Double, figure: Figure)] {
        var laid: [(start: Double, figure: Figure)] = []
        var start = 0.0
        // swift-linter:disable:next string utf8 scanning
        // REASON: ISO/IEC 14496-22 (OpenType) 5.2.1, `cmap`: a font maps Unicode scalar values to glyphs, and each figure is keyed by its scalar.
        for scalar in reading.unicodeScalars {
            guard let figure = figures[scalar] else { continue }
            laid.append((start, figure))
            start = start + figure.advance + tracked
        }
        return laid
    }

    func path(of reading: Swift.String) -> Picture.Plane.Path {
        Picture.Plane.Path(
            subpaths: laid(reading).flatMap { start, figure in
                figure.outline.transformed(by: .translation(Vector([start, 0.0]))).subpaths
            }
        )
    }

    public func width(of reading: Swift.String) -> Double {
        guard let last = laid(reading).last else { return 0 }
        return last.start + last.figure.advance
    }

    public func start(of reading: Swift.String) -> Double {
        place[0] - anchor.indent(of: 0, in: width(of: reading), direction: .leftToRight)
    }
}
