public import Picture
import Standard_Library_Extensions

extension Picture {
    public init(_ caption: Titling.Caption, at moment: Titling.Caption.Moment) {
        guard moment.shown > 0 else {
            self = .empty
            return
        }
        let plate = caption.style.plate.elements(caption.plate)
        let line = Picture(caption.transcript, at: Titling.Transcript.Moment([moment.line]))
        let content = Picture(plate + line.elements)
        let faded: Picture = moment.shown < 1 ? [.layer(Picture.Layer(content, opacity: Float(moment.shown)))] : content
        let lowered = (1 - moment.risen) * caption.style.rise
        self = lowered == 0 ? faded : [.group(Picture.Group(faded, transform: .translation(x: 0, y: lowered)))]
    }
}

extension Picture {
    public init(_ counter: Titling.Counter, at moment: Titling.Counter.Moment) {
        guard moment.shown > 0, !moment.reading.isEmpty else {
            self = .empty
            return
        }
        let move = Picture.Transform.translation(x: counter.start(of: moment.reading), y: counter.place[1])
        let placed: Picture = [.group(Picture.Group([.fill(counter.path(of: moment.reading), .solid(counter.style.ink.color))], transform: move))]
        self = moment.shown < 1 ? [.layer(Picture.Layer(placed, opacity: Float(moment.shown)))] : placed
    }
}

extension Picture {
    public init(_ headline: Titling.Headline, at moment: Titling.Headline.Moment) {
        let style = headline.style
        self.init(
            headline.placements(at: moment).map { placement in
                var content: Picture = [placement.text.placed(.init(.solid(style.ink.color)), at: placement.point, anchor: .center)]
                if let region = headline.region {
                    let inked: Picture = [placement.text.placed(.init(.solid(style.second)), at: placement.point, anchor: .center)]
                    content.elements.append(.group(Picture.Group(inked, clip: Picture.Clip(region))))
                }
                return .group(Picture.Group(content, clip: Picture.Clip(placement.slot)))
            }
        )
    }
}

extension Picture {
    public init(_ marquee: Titling.Marquee, at moment: Titling.Marquee.Moment) {
        let style = marquee.style
        let region = marquee.frame
        let (left, right, top, bottom) = (region.llx.underlying, region.urx.underlying, region.lly.underlying, region.ury.underlying)
        let cap = marquee.cap
        var elements: [Picture.Element] = []
        for (index, risen) in zip(0..<UInt(marquee.rows), moment.rows) where risen > 0 {
            let row = Ordinal(index)
            let unit = marquee.unit(row: row)
            guard unit > 0, let text = marquee.set(row: row) else { continue }
            let face = Titling.recurring(row, in: style.faces) ?? .filled
            let shape: Picture.Element =
                switch face {
                case .filled: .fill(Picture.Plane.Path(text.path), .solid(style.ink.color))
                case .outlined(let width): .stroke(Picture.Plane.Path(text.path), .solid(style.ink.color), width: width, join: .round, cap: .round)
                }
            let band = top + Double(index) * style.pitch
            let resting = band + (style.pitch + cap) / 2
            let baseline = resting + (1 - risen) * (style.rise ?? style.pitch)
            var x = left - marquee.offset(row: row, travel: moment.travel)
            var copies: [Picture.Element] = []
            while x < right {
                copies.append(.group(Picture.Group([shape], transform: .translation(x: x, y: baseline))))
                x += unit
            }
            let window =
                style.slot.map { $0.span(baseline: resting, size: style.ink.size) }
                ?? (top: band, bottom: band + style.pitch)
            let slot = Picture.Plane.Rectangle(
                llx: .quantized(left),
                lly: .quantized(Swift.max(window.top, top)),
                urx: .quantized(right),
                ury: .quantized(Swift.min(window.bottom, bottom))
            )
            elements.append(.group(Picture.Group(Picture(copies), clip: Picture.Clip(Picture.Plane.Path(slot)))))
        }
        self.init(elements)
    }
}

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
            for index in passage.within(mark) {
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

extension Picture {
    public init(_ readout: Titling.Readout, at moment: Titling.Readout.Moment) {
        guard moment.shown > 0, moment.light > 0 else {
            self = .empty
            return
        }
        let style = readout.style
        let ink = style.ink
        let line = readout.line
        let frame = readout.plate
        let (left, top) = (frame.llx.underlying, frame.lly.underlying)
        let (start, end) = (left + style.inset, frame.urx.underlying - style.inset)
        let baseline = top + style.baseline
        let past = { (glyphs: Swift.ArraySlice<Typesetting.Glyph>, words: Swift.String) in
            glyphs.dropFirst(Int(clamping: UInt(Typesetting.Text.length(of: words)))).dropFirst()
        }
        let counted = past(line.glyphs[...], readout.label)
        let after = past(counted, readout.figures(of: .zero))
        let x = { (glyphs: Swift.ArraySlice<Typesetting.Glyph>) in start + glyphs.prefix(1).reduce(line.width) { _, glyph in glyph.origin[0] } }
        let lit = style.lit(heat: moment.heat, finished: moment.finished)
        let hot = Swift.max(moment.heat, moment.finished)
        let clamp = { (value: Double) in Float(value.clamped(to: 0...1)) }
        var plate = style.plate
        plate.edge?.color = lit.faded(by: clamp(style.edge + style.heat.edge * hot))
        let body = plate.corners.path(frame)
        var content = Picture(plate.elements(frame, outline: body))
        if moment.flash > 0 { content.elements.append(.fill(body, .solid(lit.faded(by: clamp(style.flash * moment.flash))))) }
        content.elements.append(readout.opening.placed(.init(.solid(ink.color)), at: Picture.Plane.Point<2>([start, baseline])))
        content.elements.append(readout.closing.placed(.init(.solid(ink.color)), at: Picture.Plane.Point<2>([x(after), baseline])))
        let bar = style.bar
        let track = { (width: Double) in
            Picture.Plane.Path(
                Picture.Plane.Rectangle(llx: .quantized(start), lly: .quantized(top + bar.top), urx: .quantized(start + width), ury: .quantized(top + bar.top + bar.height)),
                radius: .quantized(bar.height / 2)
            )
        }
        content.elements.append(.fill(track(end - start), .solid(bar.track)))
        let share = readout.share(of: moment.count) * Swift.min(moment.shown, 1)
        let glowing: Picture = [
            .group(Picture.Group([.fill(readout.path(of: moment.count), .solid(lit))], transform: .translation(x: x(counted), y: baseline))),
            .fill(track(Swift.max((end - start) * share, bar.height)), .solid(lit)),
        ]
        let lighted = style.glow.map { $0.applied(to: glowing, strength: $0.strength(flash: moment.flash, adding: style.heat.glow * hot)) } ?? glowing
        content.elements.append(contentsOf: lighted.elements)
        let placed: Picture = [.group(Picture.Group(content, transform: readout.transform(at: moment)))]
        let opacity = Swift.min(moment.shown * style.fade, 1) * moment.light
        self = opacity < 1 ? [.layer(Picture.Layer(placed, opacity: Float(opacity)))] : placed
    }
}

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

extension Picture {
    public init(_ title: Titling.Title, at moment: Titling.Title.Moment) {
        self.init(
            title.letters(at: moment).map { letter in
                let placed = Picture.Element.group(Picture.Group([.fill(Picture.Plane.Path(letter.glyph.path), .solid(letter.color))], transform: letter.transform))
                return letter.opacity < 1 ? .layer(Picture.Layer([placed], opacity: Float(letter.opacity))) : placed
            }
        )
    }
}

extension Picture {
    public init(_ transcript: Titling.Transcript, at moment: Titling.Transcript.Moment) {
        var elements: [Picture.Element] = []
        for (((line, setting), baseline), state) in zip(zip(zip(transcript.lines, transcript.settings), transcript.baselines), moment.lines) {
            let origin = Picture.Plane.Point<2>([transcript.place[0], baseline])
            elements.append(contentsOf: Picture(setting, of: line.mark, at: state, from: origin, advance: transcript.advance, style: transcript.style).elements)
        }
        self.init(elements)
    }
}

extension Picture {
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
        let standing = Titling.standing(moment.typed, of: setting.length)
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
