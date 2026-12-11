public import Picture
public import Timeline

extension Titling {
    @frozen public struct Typing: Sendable, Hashable {
        public let series: Timeline.Series

        public init(_ count: Cardinal, from start: Rational, to end: Rational, weights: some Swift.Sequence<Rational>) {
            self.series = Timeline.Series(count, from: start, to: end, weights: weights)
        }
    }
}

extension Titling.Typing {
    public init(_ text: some Swift.StringProtocol, key: Threefry.Key, cadence: Cadence, from start: Rational, to end: Rational) {
        var glyphs: [[UInt8]] = []
        for byte in text.utf8 where byte != 0x0a {
            if byte & 0xc0 == 0x80, let last = glyphs.indices.last { glyphs[last].append(byte) } else { glyphs.append([byte]) }
        }
        let jitter = Timeline.Jitter(key: key, spread: cadence.spread)
        let weights = glyphs.indices.dropFirst().map { cadence.weight(of: glyphs, at: $0, jitter: jitter) }
        self.init(Cardinal(UInt(glyphs.count)), from: start, to: end, weights: weights)
    }
}

extension Titling.Typing {
    public var strokes: [Rational] {
        series.instants
    }

    public func standing(at instant: Rational) -> Cardinal {
        series.count(at: instant)
    }

    public func share(at instant: Rational) -> Double {
        guard !strokes.isEmpty else { return 1 }
        return Double(Int(clamping: standing(at: instant))) / Double(strokes.count)
    }

    public func lit(at instant: Rational, blink: Rational) -> Bool {
        guard blink > .zero else { return true }
        let since: Rational
        if let first = strokes.first, let last = strokes.last, instant >= first {
            guard instant >= last else { return true }
            since = instant - last
        } else {
            since = Swift.max(instant, .zero)
        }
        do throws(Timeline.Loop.Error) {
            return try Timeline.Loop(period: blink + blink).time(at: since) < blink
        } catch {
            return true
        }
    }
}
