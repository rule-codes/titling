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
    public static let hand = Self(spread: .half, word: 1.5, space: 0.7)
}

extension Titling.Typing.Cadence {
    func weight(from previous: UInt8, to next: UInt8, at position: Int, jitter: Threefry.Jitter) -> Rational {
        var weight = jitter.weight(at: UInt64(position))
        if previous == 0x20 { weight *= word }
        if next == 0x20 { weight *= space }
        return weight
    }
}
