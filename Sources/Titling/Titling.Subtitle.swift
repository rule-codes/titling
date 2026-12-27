public import Picture

extension Titling {
    @frozen public struct Subtitle {
        public let lines: [[Swift.String]]

        public var place: Picture.Plane.Point<2>

        public let style: Style

        public let words: [Word]

        public init(_ lines: [[Swift.String]], at place: Picture.Plane.Point<2>, style: Style) throws(Typesetting.Error) {
            self.lines = lines
            self.place = place
            self.style = style
            var words: [Word] = []
            let least = style.ink.size * style.least
            let fits = style.measure > 0 && style.rows > .zero
            for (line, said) in lines.enumerated() {
                var size = style.ink.size
                var rows: [Range<Int>] = []
                while true {
                    var widths: [Double] = []
                    for word in said {
                        widths.append(try style.ink.text(word, size: size).width)
                    }
                    let pair = try style.ink.text("a a", size: size).width
                    let single = try style.ink.text("a", size: size).width
                    let space = pair - 2 * single
                    rows = Self.rows(widths, space: space, measure: style.measure)
                    guard fits, rows.count > Int(clamping: style.rows), size >= least else { break }
                    size *= 0.9
                }
                var index = 0
                for (row, span) in rows.enumerated() {
                    let part = said[span]
                    let text = try style.ink.text(part.joined(separator: " "), size: size)
                    let left = place[0] - text.width / 2
                    let baseline = place[1] - Double(rows.dropFirst(row + 1).count) * size * style.leading
                    var through = ""
                    for word in part {
                        through += word
                        let set = try style.ink.text(word, size: size)
                        let right = try left + style.ink.text(through, size: size).width
                        words.append(Word(text: set, x: right - set.width, baseline: baseline, size: size, line: line, index: index))
                        through += " "
                        index += 1
                    }
                }
            }
            self.words = words
        }
    }
}

extension Titling.Subtitle {
    public var top: Double? {
        words.lazy.map { $0.baseline - style.ascent * $0.size }.min()
    }

    static func rows(_ widths: [Double], space: Double, measure: Double) -> [Range<Int>] {
        guard !widths.isEmpty else { return [] }
        let total = widths.reduce(0, +) + space * Double(widths.dropFirst().count)
        var count = Int(Swift.max(1, Swift.min(Double(widths.count), (total / measure).rounded(.up))))
        while true {
            let rows = rows(widths, space: space, count: count)
            let fits = rows.allSatisfy { row in row.count == 1 || widths[row].reduce(0, +) + space * Double(row.dropFirst().count) <= measure }
            if fits || count >= widths.count { return rows }
            count += 1
        }
    }

    static func rows(_ widths: [Double], space: Double, count: Int) -> [Range<Int>] {
        let total = widths.reduce(0, +) + space * Double(widths.dropFirst().count)
        let target = total / Double(count)
        var rows: [Range<Int>] = []
        var from = 0
        var width = 0.0
        for index in widths.indices {
            let added = width == 0 ? widths[index] : width + space + widths[index]
            if width > 0, rows.count + 1 < count, (added - target).magnitude > (width - target).magnitude {
                rows.append(from..<index)
                from = index
                width = widths[index]
            } else {
                width = added
            }
        }
        rows.append(from..<widths.count)
        return rows
    }
}
