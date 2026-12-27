public import Picture
public import Threefry
import Timeline

extension Titling.Typing {
    @frozen public struct Cadence: Hashable {
        public var spread: Threefry.Jitter.Spread

        public var word: Rational

        public var space: Rational

        public init(spread: Threefry.Jitter.Spread, word: Rational, space: Rational) {
            self.spread = spread
            self.word = word
            self.space = space
        }
    }
}

extension Titling.Typing.Cadence {
    public static let hand: Self = {
        do {
            return Self(
                spread: try Threefry.Jitter.Spread(.half),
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
