public import Picture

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
