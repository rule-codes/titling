public import Picture

extension Titling {
    /// A bare counter: a number set in figures that hold their places, so its digits do not shift as it changes,
    /// standing on a baseline at a point, with no plate, bar or chrome.
    ///
    /// The ten digits and the other characters it may show are set once, when the counter is made, each in its
    /// figure cell; the reading is its moment's, laid character by character from them, so a counter that
    /// counts sets no type as it counts.
    public struct Counter: Sendable {
        /// The characters it may show beside the digits, such as `:` for minutes and seconds.
        public let characters: Swift.String
        /// A point of the baseline: the reading's left end, its middle or its right end, as `anchor` says.
        public var place: Picture.Plane.Point<2>
        public var anchor: Direction::Direction.Horizontal.Alignment
        public let style: Style
        /// Each character's outline about its own origin, y down, and its advance, by its code point.
        let figures: [Unicode.Scalar: Figure]
        /// The extra advance after every character: the ink's tracking times its size.
        let tracked: Double

        /// A counter, its characters set once: it fails as `Typesetting.Text` does for them in the ink's font at
        /// its size. Proportional figures are set tabular, so every digit takes one advance.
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
    /// Where each character of a reading starts on the baseline, from the reading's start, and its figure; a
    /// character the counter was not made with is left out and takes no room.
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

    /// A reading's outline from its start on the baseline: each character's outline at its start.
    func path(of reading: Swift.String) -> Picture.Plane.Path {
        Picture.Plane.Path(
            subpaths: laid(reading).flatMap { start, figure in
                figure.outline.transformed(by: .translation(Vector([start, 0.0]))).subpaths
            }
        )
    }

    /// A reading's width: from its start to the end of its last character's advance, without the tracking
    /// after it. Readings of as many characters in the same places are as wide whatever their digits.
    public func width(of reading: Swift.String) -> Double {
        guard let last = laid(reading).last else { return 0 }
        return last.start + last.figure.advance
    }

    /// Where a reading starts on the baseline, so that its left end, middle or right end is at `place`.
    public func start(of reading: Swift.String) -> Double {
        place[0] - anchor.indent(of: 0, in: width(of: reading), direction: .leftToRight)
    }
}
