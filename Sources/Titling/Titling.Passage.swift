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
                for span in Self.rows(set.map({ $0.text.width }), space: space, measure: style.measure) {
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
        guard rows.count > 1, rows.popLast() != nil, let above = rows.popLast() else { return rows }
        func wide(_ row: Swift.ArraySlice<Double>) -> Double {
            row.reduce(0, +) + space * Double(row.dropFirst().count)
        }
        let pair = widths[above.lowerBound...]
        var (upper, lower) = (pair.prefix(above.count), pair.dropFirst(above.count))
        while upper.count > 2 {
            guard lower.count == 1 || wide(lower) < orphan * wide(upper) else { break }
            let shorter = upper.dropLast()
            let longer = pair.dropFirst(shorter.count)
            guard lower.count == 1 || wide(longer) <= wide(shorter) else { break }
            (upper, lower) = (shorter, longer)
        }
        rows.append(upper.indices)
        rows.append(lower.indices)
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
            _ = starts.next()
            start += 1
        }
    }

    func within(_ mark: Range<Int>) -> Range<Int> {
        mark.clamped(to: words.indices)
    }

    public func stretches(of mark: Range<Int>) -> [(from: Double, to: Double, baseline: Double)] {
        var stretches: [(from: Double, to: Double, baseline: Double)] = []
        var row: Int?
        let within = within(mark)
        for index in within {
            let word = words[index]
            let right = word.x + (index == within.last ? word.bare : word.text.width)
            if word.row == row, let last = stretches.popLast() {
                stretches.append((last.from, right, last.baseline))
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
