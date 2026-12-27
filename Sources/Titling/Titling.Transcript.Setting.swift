import Picture

extension Titling.Transcript {
    @usableFromInline struct Setting: Sendable {
        let mark: Typesetting.Text?
        let ink: Picture.Ink
        let length: Cardinal
        let lead: Int
        let rows: [Row]
        let columns: Double
    }
}

extension Titling.Transcript.Setting {
    init(_ line: Titling.Transcript.Line, style: Titling.Transcript.Style) throws(Typesetting.Error) {
        switch line.mark {
        case .prompt(let word):
            self.mark = try style.mark.text(word)
            self.ink = style.typed

        case .label(let word, _):
            self.mark = try style.mark.text(word)
            self.ink = style.said

        case .plain:
            self.mark = nil
            self.ink = style.said
        }
        self.length = line.length
        self.lead = line.lead
        var rows: [Titling.Transcript.Row] = []
        let ink = self.ink
        try line.rows(within: style.columns) { start, words throws(Typesetting.Error) in
            rows.append(Titling.Transcript.Row(start: Cardinal(UInt(clamping: start)), text: try ink.text(words)))
        }
        self.rows = rows
        self.columns = Double(lead) + Double(rows.reduce(0) { Swift.max($0, $1.paths.count) })
    }
}
