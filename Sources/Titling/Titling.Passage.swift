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
                var set: [(text: Typesetting.Text, bare: Double)] = []
                for said in paragraph.split(separator: " ") {
                    let word = try style.ink.text(Swift.String(said))
                    let trimmed = Self.bare(said)
                    let bare = trimmed.count == said.count || trimmed.isEmpty ? word.width : try style.ink.text(Swift.String(trimmed)).width
                    set.append((word, bare))
                }
                for span in Self.rows(set.map(\.text.width), space: space, measure: style.measure) {
                    var x = 0.0
                    for index in span {
                        let left = x > 0 ? x + space : 0
                        words.append(Word(text: set[index].text, x: place[0] + left, baseline: place[1] + Double(row) * size * style.leading, row: row, bare: set[index].bare))
                        x = left + set[index].text.width
                    }
                    row += 1
                }
                if set.isEmpty { row += 1 }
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

    /// `word` without the punctuation that ends it.
    static func bare(_ word: Substring) -> Substring {
        var word = word
        while let last = word.last, last.isPunctuation { word = word.dropLast() }
        return word
    }

    /// Words of `widths` broken into rows within `measure`, `space` between two words of a row: a row breaks
    /// before a word that would end beyond the measure. Where that leaves the last of several rows a single
    /// word, or narrower than `orphan` of the row above it, words of the row above come down to stand with it:
    /// as long as the row above keeps two words and stays the wider of the two.
    static func rows(_ widths: [Double], space: Double, measure: Double) -> [Range<Int>] {
        var rows: [Range<Int>] = []
        var from = 0
        var x = 0.0
        for index in widths.indices {
            if x > 0, x + space + widths[index] > measure {
                rows.append(from..<index)
                from = index
                x = 0
            }
            x = (x > 0 ? x + space : 0) + widths[index]
        }
        if from < widths.count { rows.append(from..<widths.count) }
        guard rows.count > 1, let last = rows.indices.last else { return rows }
        func wide(_ row: Range<Int>) -> Double {
            row.reduce(0) { $0 + widths[$1] } + space * Double(row.dropFirst().count)
        }
        while rows[last - 1].count > 2 {
            let (above, below) = (rows[last - 1], rows[last])
            guard below.count == 1 || wide(below) < orphan * wide(above) else { break }
            let (shorter, longer) = (above.lowerBound..<(above.upperBound - 1), (below.lowerBound - 1)..<below.upperBound)
            guard below.count == 1 || wide(longer) <= wide(shorter) else { break }
            (rows[last - 1], rows[last]) = (shorter, longer)
        }
        return rows
    }

    /// The share of the row above it under which a last row is an orphan: a word or two alone under a full row.
    static let orphan = 1.0 / 3

    /// The words of `text` that `phrase` covers, counted as a passage counts them; nil where the phrase's
    /// words do not stand in the text in that order, one after another. The phrase's last word also stands
    /// where the text's word ends in punctuation the phrase leaves out.
    public static func span(of phrase: Swift.String, in text: Swift.String) -> Range<Int>? {
        let all = text.split(whereSeparator: { $0 == " " || $0 == "\n" })
        let wanted = phrase.split(separator: " ")
        guard let end = wanted.last, all.count >= wanted.count else { return nil }
        let start = (0...(all.count - wanted.count)).first { start in
            let last = all[start + wanted.count - 1]
            return all[start..<start + wanted.count - 1].elementsEqual(wanted.dropLast()) && (last == end || bare(last) == end)
        }
        return start.map { $0..<$0 + wanted.count }
    }

    /// The stretches a mark's rule takes, one for each row its words stand in: from the first word's left
    /// end to the last word's right end, and not under the punctuation that ends the mark.
    public func stretches(of mark: Range<Int>) -> [(from: Double, to: Double, baseline: Double)] {
        var stretches: [(from: Double, to: Double, baseline: Double)] = []
        var row: Int?
        let within = mark.clamped(to: 0..<words.count)
        for index in within {
            let word = words[index]
            let right = word.x + (index == within.upperBound - 1 ? word.bare : word.text.width)
            if word.row == row, let last = stretches.indices.last {
                stretches[last].to = right
            } else {
                stretches.append((word.x, right, word.baseline))
                row = word.row
            }
        }
        return stretches
    }
}
