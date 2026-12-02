public import Picture

extension Titling {
    /// Prose set ragged right within a measure, from the left end of its first baseline: a row breaks before
    /// a word that would end beyond the measure, and a line feed starts a new row. Some runs of its words are
    /// marks: a mark's words take the style's second colour and a rule is drawn under them from left to right,
    /// by the mark's share of the moment. A source may stand under the last row. Every word is set once, when
    /// the passage is made.
    public struct Passage: Sendable {
        public let text: Swift.String

        /// The runs of words that are marked, each a range of the words counted from zero.
        public let marks: [Range<Int>]

        public let source: Swift.String?

        /// The left end of the first row's baseline.
        public var place: Picture.Plane.Point<2>

        public let style: Style

        /// Every word as it was set, row by row.
        public let words: [Word]

        /// The source as it was set.
        let cited: Typesetting.Text?

        /// A passage, its words set once: it fails as `Typesetting.Text` does for a word in the style's ink.
        public init(
            _ text: Swift.String,
            marks: [Range<Int>] = [],
            source: Swift.String? = nil,
            at place: Picture.Plane.Point<2>,
            style: Style
        ) throws(Typesetting.Error) {
            self.text = text
            self.marks = marks
            self.source = source
            self.place = place
            self.style = style
            let size = style.ink.size
            let pair = try style.ink.text("a a").width
            let single = try style.ink.text("a").width
            let space = pair - 2 * single
            var words: [Word] = []
            var row = 0
            for paragraph in text.split(separator: "\n", omittingEmptySubsequences: false) {
                var x = 0.0
                for said in paragraph.split(separator: " ") {
                    let word = try style.ink.text(Swift.String(said))
                    if x > 0, x + space + word.width > style.measure {
                        row += 1
                        x = 0
                    }
                    let left = x > 0 ? x + space : 0
                    words.append(Word(text: word, x: place[0] + left, baseline: place[1] + Double(row) * size * style.leading, row: row))
                    x = left + word.width
                }
                row += 1
            }
            self.words = words
            self.cited = try source.map { source throws(Typesetting.Error) in try style.source.text(source) }
        }
    }
}

extension Titling.Passage {
    /// The baseline of the last row; the place's for a passage of no words.
    public var last: Double {
        words.last?.baseline ?? place[1]
    }

    /// The baseline of the source: the style's `gap` of the ink's size below the last row.
    public var cite: Double {
        last + style.gap * style.ink.size
    }

    /// The words of `text` that `phrase` covers, counted as a passage counts them; nil where the phrase's
    /// words do not stand in the text in that order, one after another.
    public static func span(of phrase: Swift.String, in text: Swift.String) -> Range<Int>? {
        let all = text.split(whereSeparator: { $0 == " " || $0 == "\n" })
        let wanted = phrase.split(separator: " ")
        guard !wanted.isEmpty, all.count >= wanted.count else { return nil }
        for start in 0...(all.count - wanted.count) where all[start..<start + wanted.count].elementsEqual(wanted) {
            return start..<start + wanted.count
        }
        return nil
    }

    /// The stretches a mark's rule takes, one for each row its words stand in: from the first word's left
    /// end to the last word's right end.
    func stretches(of mark: Range<Int>) -> [(from: Double, to: Double, baseline: Double)] {
        var stretches: [(from: Double, to: Double, baseline: Double)] = []
        var row: Int?
        for index in mark.clamped(to: 0..<words.count) {
            let word = words[index]
            if word.row == row, let last = stretches.indices.last {
                stretches[last].to = word.x + word.text.width
            } else {
                stretches.append((word.x, word.x + word.text.width, word.baseline))
                row = word.row
            }
        }
        return stretches
    }
}
