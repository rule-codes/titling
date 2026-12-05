import Picture

extension Picture {
    /// One set line from the start of its first baseline: the mark, the standing glyphs of each row, and the
    /// caret in the cell after the last of them, all faded by how much of the line shows. A row's standing
    /// glyphs are the first of those it was set with.
    init(
        _ setting: Titling.Transcript.Setting,
        of mark: Titling.Transcript.Line.Mark,
        at moment: Titling.Transcript.Line.Moment,
        from origin: Picture.Plane.Point<2>,
        advance: Double,
        style: Titling.Transcript.Style
    ) {
        guard moment.shown > 0 else {
            self = .empty
            return
        }
        var content: [Picture.Element] = []
        let marked = Float(Swift.min(moment.marked, 1))
        if marked > 0, let text = setting.mark {
            let color: Picture.Color
            switch mark {
            case .label(_, let own): color = own
            case .prompt, .plain: color = style.mark.color
            }
            content.append(text.placed(.init(.solid(color.faded(by: marked))), at: origin))
        }
        let start = origin[0] + Double(setting.lead) * advance
        let standing = Titling.standing(moment.typed, of: Cardinal(UInt(setting.length)))
        let rows = setting.rows
        for (number, row) in rows.enumerated() where row.standing(standing) > 0 {
            let baseline = origin[1] + Double(number) * style.leading
            let path = row.path(standing: row.standing(standing))
            content.append(.group(Picture.Group([.fill(path, .solid(setting.ink.color))], transform: .translation(x: start, y: baseline))))
        }
        if moment.caret > 0, let place = rows.lastIndex(where: { $0.start <= Int(bitPattern: standing) }) {
            let caret = style.caret
            let cell = start + Double(Int(bitPattern: rows[place].standing(standing))) * advance
            let baseline = origin[1] + Double(place) * style.leading
            let body = Picture.Plane.Rectangle(
                llx: .quantized(cell + caret.left),
                lly: .quantized(baseline - caret.top),
                urx: .quantized(cell + advance - caret.right),
                ury: .quantized(baseline + caret.bottom)
            )
            let block: Picture = [.fill(Picture.Plane.Path(body, radius: .quantized(caret.radius)), .solid(caret.color.faded(by: Float(Swift.min(moment.caret, 1)))))]
            content.append(contentsOf: (caret.glow.map { $0.applied(to: block) } ?? block).elements)
        }
        let picture = Picture(content)
        self = moment.shown < 1 ? [.layer(Picture.Layer(picture, opacity: Float(moment.shown)))] : picture
    }
}
