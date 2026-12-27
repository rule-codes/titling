public import Picture
public import Threefry
public import Timeline

extension Titling {
    @frozen public struct Typing: Hashable {
        public let series: Timeline.Series

        public init(_ count: Cardinal, from start: Rational, to end: Rational, weights: some Swift.Sequence<Rational>) throws(Timeline.Series.Error) {
            self.series = try Timeline.Series(count, from: start, to: end, weights: weights)
        }
    }
}

extension Titling.Typing {
    public init(_ text: some Swift.StringProtocol, key: Threefry.Key, cadence: Cadence, from start: Rational, to end: Rational) throws(Timeline.Series.Error) {
        let jitter = Threefry.Jitter(key: key, spread: cadence.spread)
        var weights: [Rational] = []
        weights.reserveCapacity(text.utf8.dropLast().count)
        var previous: UInt8?
        var count = 0
        for byte in text.utf8 where byte != 0x0a && byte & 0xc0 != 0x80 {
            if let previous { weights.append(cadence.weight(from: previous, to: byte, at: count, jitter: jitter)) }
            previous = byte
            count += 1
        }
        try self.init(Cardinal(UInt(count)), from: start, to: end, weights: weights)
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
