public import Picture

extension Picture {
    public init(_ passage: Titling.Passage, at moment: Titling.Passage.Moment) {
        guard moment.shown > 0.001 else {
            self = .empty
            return
        }
        let style = passage.style
        let size = style.ink.size
        var elements: [Picture.Element] = passage.words.map { word in
            word.text.placed(.init(.solid(style.ink.color)), at: Picture.Plane.Point<2>([word.x, word.baseline]))
        }
        for (mark, share) in zip(passage.marks, moment.marks) where share > 0.001 {
            let drawn = Swift.min(share, 1)
            for index in mark.clamped(to: 0..<passage.words.count) {
                let word = passage.words[index]
                elements.append(word.text.placed(.init(.solid(style.second.with(alpha: Float(drawn)))), at: Picture.Plane.Point<2>([word.x, word.baseline])))
            }
            let stretches = passage.stretches(of: mark)
            var left = stretches.reduce(0) { $0 + $1.to - $1.from } * drawn
            for stretch in stretches where left > 0 {
                let length = Swift.min(left, stretch.to - stretch.from)
                let top = stretch.baseline + style.drop * size
                let rule = Picture.Plane.Rectangle(
                    llx: .quantized(stretch.from),
                    lly: .quantized(top),
                    urx: .quantized(stretch.from + length),
                    ury: .quantized(top + style.weight * size)
                )
                elements.append(.fill(Picture.Plane.Path(rule), .solid(style.rule)))
                left -= length
            }
        }
        if moment.source > 0.001, let cited = passage.cited {
            let fill = Picture.Shape.Fill(.solid(style.source.color.with(alpha: Float(Swift.min(moment.source, 1)))))
            elements.append(cited.placed(fill, at: Picture.Plane.Point<2>([passage.place[0], passage.cite])))
        }
        self = moment.shown < 1 ? [.layer(Picture.Layer(Picture(elements), opacity: Float(moment.shown)))] : Picture(elements)
    }
}
