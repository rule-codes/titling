public import Picture

extension Titling {
    @frozen public struct Passage {
        public let text: Swift.String

        public let marks: [Range<Int>]

        public let source: Swift.String?

        public var place: Picture.Plane.Point<2>

        public let style: Style

        public let words: [Word]

        let cited: Typesetting.Text?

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
    public var last: Double {
        words.last?.baseline ?? place[1]
    }

    public var cite: Double {
        last + style.gap * style.ink.size
    }

    static func bare(_ word: Substring) -> Substring {
        var word = word
        while let last = word.last, last.isPunctuation { word = word.dropLast() }
        return word
    }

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

    static let orphan = 1.0 / 3

    public static func span(of phrase: Swift.String, in text: Swift.String) -> Range<Int>? {
        var length = 0
        var counting = Words(Substring(phrase), lines: false)
        while counting.next() != nil { length += 1 }
        guard length > 0 else { return nil }
        var starts = Words(Substring(text), lines: true)
        var start = 0
        while true {
            var candidates = starts
            var wanted = Words(Substring(phrase), lines: false)
            var place = 0
            var matched = true
            while let want = wanted.next() {
                guard let word = candidates.next() else { return nil }
                place += 1
                guard place == length ? word == want || bare(word) == want : word == want else {
                    matched = false
                    break
                }
            }
            if matched { return start..<start + length }
            guard starts.next() != nil else { return nil }
            start += 1
        }
    }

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

extension Titling.Passage: Swift.Equatable {}
extension Titling.Passage: Swift.Hashable {}
