public import Picture

extension Picture {
    public init(_ subtitle: Titling.Subtitle, at moment: Titling.Subtitle.Moment) {
        let style = subtitle.style
        var elements: [Picture.Element] = []
        if moment.band > 0, let band = style.band, let top = subtitle.top, let paper = band(top) {
            elements.append(moment.band < 1 ? .layer(Picture.Layer([paper], opacity: Float(moment.band))) : paper)
        }
        for (word, shown) in zip(subtitle.words, moment.words) where shown > 0.001 {
            let fill = Picture.Shape.Fill(.solid(style.ink.color.with(alpha: Float(style.opacity * shown))))
            let point = Picture.Plane.Point<2>([word.x, word.baseline + style.rise * word.size * (1 - shown)])
            elements.append(
                .layer(
                    Picture.Layer(
                        [word.text.placed(fill, at: point)],
                        effects: [.blur(.init(deviation: style.blur.whole + style.blur.coming * (1 - shown)))],
                        blend: style.blend
                    )
                )
            )
        }
        self.init(elements)
    }
}
