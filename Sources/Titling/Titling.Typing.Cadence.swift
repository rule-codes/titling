public import Picture
import Threefry
import Timeline

extension Titling.Typing {
    @frozen public struct Cadence: Hashable {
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
            preconditionFailure()
        }
    }()
}

extension Titling.Typing.Cadence {
    func weight(from previous: UInt8, to next: UInt8, at position: Int, jitter: Threefry.Jitter) -> Rational {
        var weight = jitter.weight(at: UInt64(position))
        if previous == 0x20 { weight *= word }
        if next == 0x20 { weight *= space }
        return weight
    }
}
