import Picture
import Testing
import Threefry
import Timeline

@testable import Titling

@Suite struct `Typing Tests` {
    static let cadence = Titling.Typing.Cadence.hand

    static var end: Rational {
        get throws { try Rational(numerator: 9, denominator: 2) }
    }

    @Test func `a cadence strikes one key for each character, the first at the start and the last at the end, never going back`() throws {
        let text = "swift build --product film"
        let typing = try Titling.Typing(text, key: Threefry.Key(1, 2), cadence: Self.cadence, from: Rational(1), to: try Self.end)
        #expect(typing.strokes.count == text.count)
        #expect(typing.strokes.first == Rational(1))
        let end = try Self.end
        #expect(typing.strokes.last == end)
        #expect(zip(typing.strokes, typing.strokes.dropFirst()).allSatisfy { $0 <= $1 })
        #expect(try Titling.Typing("", key: Threefry.Key(1, 2), cadence: Self.cadence, from: .zero, to: try Self.end).strokes.isEmpty)
    }

    @Test func `a cadence's instants are a function of its key: one key types alike, another otherwise`() throws {
        let text = "proceeding anyway, as asked"
        let one = try Titling.Typing(text, key: Threefry.Key(55, 7), cadence: Self.cadence, from: .zero, to: try Self.end)
        let again = try Titling.Typing(text, key: Threefry.Key(55, 7), cadence: Self.cadence, from: .zero, to: try Self.end)
        let other = try Titling.Typing(text, key: Threefry.Key(56, 7), cadence: Self.cadence, from: .zero, to: try Self.end)
        #expect(one == again)
        #expect(one != other)
    }

    @Test func `weights that are not above zero, or an end before the start, give no typing`() {
        #expect(throws: Timeline.Series.Error.weights) { try Titling.Typing(3, from: .zero, to: Rational(1), weights: [Rational(1)]) }
        #expect(throws: Timeline.Series.Error.weights) { try Titling.Typing(2, from: .zero, to: Rational(1), weights: [.zero]) }
        #expect(throws: Timeline.Series.Error.order) { try Titling.Typing("ab", key: Threefry.Key(1, 2), cadence: Self.cadence, from: Rational(1), to: .zero) }
    }

    @Test func `without spread a gap is a plain gap, times the word's before a word and the space's before a space`() throws {
        let even = Titling.Typing.Cadence(spread: try Threefry.Jitter.Spread(.zero), word: try Rational(numerator: 3, denominator: 2), space: try Rational(numerator: 7, denominator: 10))
        let typing = try Titling.Typing("ab c", key: Threefry.Key(9, 9), cadence: even, from: .zero, to: try Rational(numerator: 16, denominator: 5))
        #expect(typing.strokes == [.zero, Rational(1), try Rational(numerator: 17, denominator: 10), try Rational(numerator: 16, denominator: 5)])
    }

    @Test func `a line's moment takes the typed share and the caret from its typing`() throws {
        let typing = try Titling.Typing(4, from: Rational(1), to: Rational(2), weights: [Rational(1), Rational(1), Rational(1)])
        let blink = try Rational(numerator: 1, denominator: 4)
        #expect(Titling.Transcript.Line.Moment(typing, at: .zero, blink: blink) == .init(typed: 0, caret: 1))
        #expect(Titling.Transcript.Line.Moment(typing, at: Rational(2), blink: blink) == .init(typed: 1, caret: 1))
        #expect(Titling.Transcript.Line.Moment(typing, at: Rational(2) + blink, blink: blink) == .init(typed: 1, caret: 0))
    }

    static let recorded: [Swift.String] = [
        "1/1", "347927/295042", "197116/147521", "212796/147521", "478197/295042", "493583/295042",
        "1082401/590084", "1166401/590084", "1271961/590084", "1366811/590084", "1449341/590084", "746059/295042",
        "412352/147521", "430412/147521", "893269/295042", "41817/13411", "476507/147521", "981819/295042",
        "1023749/295042", "525227/147521", "1087169/295042", "553997/147521", "1187689/295042", "615842/147521",
        "641567/147521", "9/2", "0/1", "11988/50557", "21609/50557", "27252/50557", "2529/3889", "38403/50557",
        "49851/50557", "56457/50557", "61335/50557", "66582/50557", "152505/101114", "95652/50557", "100278/50557",
        "106506/50557", "117990/50557", "125442/50557", "133299/50557", "10854/3889", "1458711/505570",
        "795978/252785", "833328/252785", "175221/50557", "389241/101114", "404847/101114", "420327/101114",
        "439083/101114", "9/2",
    ]

    @Test func `a cadence strikes the instants recorded for it`() throws {
        let typing = try Titling.Typing("swift build --product film", key: Threefry.Key(1, 2), cadence: Self.cadence, from: Rational(1), to: try Self.end)
        let other = try Titling.Typing("proceeding anyway, as asked", key: Threefry.Key(55, 7), cadence: Self.cadence, from: .zero, to: try Self.end)
        let instants = (typing.strokes + other.strokes).map { "\($0.numerator)/\($0.denominator)" }
        #expect(instants == Self.recorded, "\(instants)")
    }

    @Test func `a gap's draw is the top ten bits of the key's block at the character's position`() throws {
        let text = "a typist's rhythm"
        let key = Threefry.Key(1, 0x7479_7065)
        let characters = Swift.Array(text)
        let weights = try characters.indices.dropFirst().map { position in
            let bits = Int(Threefry.block(key: key, counter: Threefry.Block(UInt64(position), 0)).first >> 54)
            let after = characters[position - 1] == " " ? 3 : 2
            let space = characters[position] == " " ? 7 : 10
            return try Rational(numerator: (512 + bits) * after * space, denominator: 1024 * 2 * 10)
        }
        let expected = try Titling.Typing(Cardinal(UInt(characters.count)), from: .zero, to: try Self.end, weights: weights)
        #expect(try Titling.Typing(text, key: key, cadence: Self.cadence, from: .zero, to: try Self.end) == expected)
    }

    @Test func `a cadence strikes one key for each glyph, a line feed none, at the jitter's weights`() throws {
        let key = Threefry.Key(3, 4)
        let typing = try Titling.Typing("ab\ncd", key: key, cadence: Self.cadence, from: .zero, to: try Self.end)
        let jitter = Threefry.Jitter(key: key, spread: Self.cadence.spread)
        let weights = [jitter.weight(at: 1), jitter.weight(at: 2), jitter.weight(at: 3)]
        #expect(try typing == Titling.Typing(4, from: .zero, to: try Self.end, weights: weights))
        #expect(typing.strokes == typing.series.instants)
        for instant in typing.strokes + [.zero, try Self.end + 1] {
            #expect(Int(clamping: typing.standing(at: instant)) == typing.strokes.filter { $0 <= instant }.count)
        }
    }

    @Test func `the hand's cadence spreads by half, waits half as long again before a word and seven tenths before a space`() throws {
        #expect(Self.cadence.spread.share == .half)
        #expect(Self.cadence.word == (try Rational(numerator: 3, denominator: 2)))
        #expect(Self.cadence.space == (try Rational(numerator: 7, denominator: 10)))
    }

    @Test func `a caret that does not blink is always lit, and a typing of nothing has typed all of it`() throws {
        let typing = try Titling.Typing(2, from: Rational(1), to: Rational(2), weights: [Rational(1)])
        for instant in [.zero, Rational(1), try Rational(numerator: 3, denominator: 2), Rational(2), Rational(9)] {
            #expect(typing.lit(at: instant, blink: .zero))
            #expect(typing.lit(at: instant, blink: Rational(-1)))
        }
        #expect(try Titling.Typing(.zero, from: .zero, to: Rational(1), weights: []).share(at: .zero) == 1)
    }

    @Test func `the caret is lit while keys are struck, and blinks from the last stroke and before the first`() throws {
        let typing = try Titling.Typing(2, from: Rational(4), to: Rational(8), weights: [Rational(1)])
        let lit = try (-2...12).map { typing.lit(at: Rational($0), blink: try Rational(numerator: 1, denominator: 1)) }
        #expect(lit == [true, true, true, false, true, false, true, true, true, true, true, false, true, false, true])
    }
}
