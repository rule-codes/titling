public import Picture

extension Titling {
    @frozen public struct Headline {
        public let lines: [Line]
        public var place: Picture.Plane.Point<2>
        public var region: Picture.Plane.Path?
        public let style: Style
        public let size: Double
        let cap: Double
        let texts: [Typesetting.Text]

        public init(_ lines: [Line], at place: Picture.Plane.Point<2>, region: Picture.Plane.Path? = nil, style: Style) throws(Typesetting.Error) {
            self.lines = lines
            self.place = place
            self.region = region
            self.style = style
            let block = try style.ink.text(lines.map(\.text).joined(separator: "\n"))
            let size = block.size(fitting: style.measure, maximum: style.ink.size)
            self.size = size
            self.cap = try Typesetting.Metrics(font: style.ink.font, size: size).cap
            var texts: [Typesetting.Text] = []
            for line in lines {
                texts.append(try style.ink.text(line.text, size: size))
            }
            self.texts = texts
        }
    }
}

extension Titling.Headline {
    func baselines(opened: Double) -> [Double] {
        let pitch = style.pitch * size
        let middle = place[1]
        let first = middle + (cap - pitch * Double(lines.dropFirst().count)) / 2
        let alone = middle + cap / 2
        return lines.indices.map { index in
            let baseline = first + Double(index) * pitch
            return index == 0 ? alone + (baseline - alone) * opened : baseline
        }
    }

    public func placements(at moment: Moment) -> [Placement] {
        let baselines = baselines(opened: moment.opened)
        var placements: [Placement] = []
        for (index, state) in zip(lines.indices, moment.lines) where state.risen > 0 && state.gone < 1 {
            let lift = ((1 - state.risen) - state.gone) * size * style.rise
            let (top, bottom) = style.slot.span(baseline: baselines[index], size: size)
            let slot = Picture.Plane.Rectangle(
                llx: .quantized(place[0] - style.span / 2),
                lly: .quantized(top),
                urx: .quantized(place[0] + style.span / 2),
                ury: .quantized(bottom)
            )
            let point = Picture.Plane.Point<2>([place[0] + lines[index].offset + state.drift, baselines[index] + lift])
            placements.append(Placement(text: texts[index], point: point, slot: Picture.Plane.Path(slot)))
        }
        return placements
    }
}

extension Titling.Headline: Swift.Equatable {}
extension Titling.Headline: Swift.Hashable {}
