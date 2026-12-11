public import Picture
import Timeline

extension Titling.Typing {
    @frozen public struct Cadence: Sendable, Hashable {
        public var spread: Rational

        public var word: Rational

        public var space: Rational

        public init(spread: Rational, word: Rational, space: Rational) {
            self.spread = spread
            self.word = word
            self.space = space
        }
    }
}

extension Titling.Typing.Cadence {
    public static let hand: Self = {
        do throws(Rational.Error) {
            return Self(
                spread: try Rational(numerator: 1, denominator: 2),
                word: try Rational(numerator: 3, denominator: 2),
                space: try Rational(numerator: 7, denominator: 10)
            )
        } catch {
            preconditionFailure("a hand's cadence is three shares")
        }
    }()
}

extension Titling.Typing.Cadence {
    func weight(of glyphs: [[UInt8]], at position: Int, jitter: Timeline.Jitter) -> Rational {
        var weight = jitter.weight(at: UInt64(position))
        if glyphs[position - 1] == [0x20] { weight *= word }
        if glyphs[position] == [0x20] { weight *= space }
        return weight
    }
}
