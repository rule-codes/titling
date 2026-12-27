import Picture
import Picture_Test_Support
import Testing
import Timeline

@testable import Titling

@Suite struct `Graphics Tests` {
    static func transcript(_ font: ISO.`14496`.`22`.FontFile, columns: Cardinal? = nil) -> Titling.Transcript.Style {
        Titling.Transcript.Style(
            typed: Picture.Ink(font, 20),
            said: Picture.Ink(font, 20, Picture.Color(gray: 0.8)),
            mark: Picture.Ink(font, 20, Picture.Color(hex: 0xFF0000)),
            leading: 32,
            caret: .init(color: Picture.Color(hex: 0xFF0000), left: 1, right: 1, top: 17, bottom: 5, radius: 1, glow: .init(deviation: 4, strength: 0.5)),
            columns: columns
        )
    }

    static let glass = Picture.Glass(
        .body(.init(index: 1.5)),
        tint: Picture.Color(gray: 1, alpha: 0.1),
        frost: 4
    )

    static let glassy = Picture.Surface.glass(glass, thickness: 12, boundary: 14, distance: 10)

    static func pane(in picture: Picture) -> Picture.Glass.Pane? {
        for element in picture.elements {
            switch element {
            case .pane(let pane): return pane
            case .group(let group): if let pane = pane(in: group.content) { return pane }
            case .layer(let layer): if let pane = pane(in: layer.content) { return pane }
            default: continue
            }
        }
        return nil
    }

    static func readout(_ font: ISO.`14496`.`22`.FontFile, surface: Picture.Surface = .fill(.black)) throws -> Titling.Readout {
        try Titling.Readout(
            "FRAME",
            of: "/ ",
            total: 1650,
            at: Picture.Plane.Point<2>([400, 20]),
            anchor: .trailing,
            style: .init(
                ink: Picture.Ink(font, 24, Picture.Color(gray: 0.7)),
                accent: [.white, Picture.Color(hex: 0xFF0000)],
                finish: Picture.Color(hex: 0x0000FF),
                plate: .init(surface: surface, corners: .circular(10), edge: .init(color: .white, pen: 2)),
                height: 60,
                inset: 16,
                baseline: 34,
                edge: 0.2,
                flash: 0.5,
                bar: .init(top: 44, height: 4, track: Picture.Color(gray: 0.3)),
                glow: .init(deviation: 5, strength: 0.3, flash: 0.5),
                heat: .init(edge: 0.5, glow: 0.5),
                grow: 0.4,
                fade: 3
            )
        )
    }

    @Test func `a share of a line's characters stands floor of the share times their count, and k over n stands k`() {
        let count = 49
        for k in 0...count {
            #expect(Titling.standing(Double(k) / Double(count), of: Cardinal(UInt(count))) == Cardinal(UInt(k)))
        }
        for share in stride(from: 0.0001, to: 1, by: 0.0037) {
            let standing = Int(bitPattern: Titling.standing(share, of: Cardinal(UInt(count))))
            #expect(Double(standing) / Double(count) <= share && Double(standing + 1) / Double(count) > share, "\(share)")
        }
        #expect(Titling.standing(-0.5, of: Cardinal(UInt(count))) == 0)
        #expect(Titling.standing(1.5, of: Cardinal(UInt(count))) == Cardinal(UInt(count)))
    }

    @Test func `a typed line shows the glyphs its share stands, as the line of only those glyphs would`() throws {
        let text = "swift run film\nproceeding e\u{301}anyway."
        let origin = Picture.Plane.Point<2>([10, 40])
        let style = Self.transcript(Fonts.mono)
        let line = Titling.Transcript.Line(.prompt(">"), text)
        let count = Int(clamping: line.length)
        #expect(count == 34)
        let set = try Titling.Transcript([line], at: origin, style: style)
        let bytes = Swift.Array(text.utf8)
        for k in [0, 1, 7, 14, 15, 20, 27, 28, count] {
            let ends = bytes.indices.filter { bytes[$0] & 0xc0 != 0x80 } + [bytes.count]
            let prefix = ends.lazy.map { Swift.String(decoding: bytes[..<$0], as: UTF8.self) }.first { Int(bitPattern: Typesetting.Text.length(of: $0)) == k } ?? text
            let typed = Picture(set, at: .init([.init(typed: Double(k) / Double(count))]))
            let alone = Picture(try Titling.Transcript([.init(.prompt(">"), prefix)], at: origin, style: style), at: .init([.resting]))
            #expect(typed == alone, "\(k) glyphs")
        }
    }

    @Test func `a typed line is its words under its prompt`() {
        let line = Titling.Transcript.Line(typing: "swift run film", prompt: ">")
        #expect(line == Titling.Transcript.Line(.prompt(">"), "swift run film"))
        #expect(line.lead == 2)
    }

    @Test func `rows break at line feeds and before a word past the columns, a diagnostic's rows under its first word`() throws {
        let line = Titling.Transcript.Line(.label("note:", Picture.Color(hex: 0x00FFFF)), "one two three\nfour")
        var whole: [(start: Int, words: Swift.String)] = []
        line.rows(within: nil) { whole.append(($0, $1)) }
        #expect(whole.map(\.words) == ["one two three", "four"])
        #expect(whole.map(\.start) == [0, 13])
        var narrow: [(start: Int, words: Swift.String)] = []
        line.rows(within: 12) { narrow.append(($0, $1)) }
        #expect(narrow.map(\.words) == ["one", "two", "three", "four"])
        #expect(narrow.map(\.start) == [0, 4, 8, 13])
        #expect(try Titling.Transcript.Setting(line, style: Self.transcript(Fonts.mono)).columns == 6 + 13)
    }

    @Test func `typing strikes its first key at the start and its last at the end, at the weights' gaps`() throws {
        let start = try Rational(numerator: 1, denominator: 2)
        let end = try Rational(numerator: 3, denominator: 2)
        let typing = try Titling.Typing(4, from: start, to: end, weights: [Rational(1), Rational(2), Rational(1)])
        #expect(typing.strokes == [start, try Rational(numerator: 3, denominator: 4), try Rational(numerator: 5, denominator: 4), end])
        #expect(typing.standing(at: .zero) == 0)
        #expect(typing.standing(at: start) == 1)
        #expect(typing.standing(at: end) == 4)
        #expect(typing.share(at: try Rational(numerator: 4, denominator: 5)) == 0.5)
        let blink = try Rational(numerator: 1, denominator: 4)
        #expect(typing.lit(at: .zero, blink: blink))
        #expect(!typing.lit(at: try Rational(numerator: 3, denominator: 10), blink: blink))
        #expect(typing.lit(at: Rational(1), blink: blink))
        #expect(!typing.lit(at: end + blink, blink: blink))
    }

    @Test func `a headline's lines are set at the one size that fits the widest to the measure`() throws {
        let headline = try Titling.Headline(
            [.init("A CIRCLE."), .init("FOR NOW, AND LONGER")],
            at: Picture.Plane.Point<2>([500, 300]),
            style: .init(
                ink: .init(font: Fonts.sans, size: 400, color: .white),
                second: .black,
                measure: 640,
                pitch: 0.9,
                rise: 0.95,
                slot: .init(above: 0.8, below: 0.1),
                span: 1000
            )
        )
        let placed = headline.placements(at: .init([.resting, .resting]))
        #expect(placed.count == 2)
        #expect(placed.allSatisfy { $0.text.width <= 640 + 1e-6 })
        #expect(Swift.abs((placed.map(\.text.width).max() ?? 0) - 640) < 1e-6)
        #expect(Swift.abs(placed[1].point[1] - placed[0].point[1] - 0.9 * headline.size) < 1e-9)
        #expect(Picture(headline, at: .init([.hidden, .hidden])) == .empty)
        #expect(Picture(headline, at: .init([.init(risen: 1, gone: 1), .hidden])) == .empty)
    }

    @Test func `every list's moment has a hidden that draws nothing and a resting that draws it whole`() throws {
        let headline = try Titling.Headline(
            [.init("A CIRCLE."), .init("FOR NOW")],
            at: Picture.Plane.Point<2>([500, 300]),
            style: .init(
                ink: .init(font: Fonts.sans, size: 100, color: .white),
                second: .black,
                measure: 640,
                pitch: 0.9,
                rise: 0.95,
                slot: .init(above: 0.8, below: 0.1),
                span: 1000
            )
        )
        #expect(Picture(headline, at: .hidden) == .empty)
        #expect(Picture(headline, at: .resting(2)) == Picture(headline, at: .init([.resting, .resting], opened: 1)))
        let transcript = try Titling.Transcript(
            [.init(.prompt(">"), "one"), .init(.plain, "two")],
            at: Picture.Plane.Point<2>([10, 40]),
            style: Self.transcript(Fonts.mono)
        )
        #expect(Picture(transcript, at: .hidden) == .empty)
        #expect(Picture(transcript, at: .resting(2)) == Picture(transcript, at: .init([.resting, .resting])))
        #expect(Picture(transcript, at: .resting(2)) != .empty)
    }

    @Test func `a readout's light dims it in the same layer its growth fades, without shrinking it`() throws {
        let readout = try Self.readout(Fonts.sans)
        let lit = Picture(readout, at: .init(count: 66, shown: 0.2))
        let dim = Picture(readout, at: .init(count: 66, shown: 0.2, light: 0.5))
        guard case .layer(let bright) = lit.elements.first, case .layer(let faint) = dim.elements.first else {
            Issue.record("a readout coming in is a layer")
            return
        }
        #expect(bright.opacity == 0.6 && faint.opacity == 0.3)
        #expect(bright.content == faint.content)
    }

    @Test func `a readout's count has one advance, so its plate and its total stand still whatever it reads`() throws {
        let readout = try Self.readout(Fonts.sans)
        #expect(readout.figures(of: 66) == "0066")
        #expect(readout.figures(of: 1650) == "1650")
        #expect(readout.figures(of: 9999) == "1650")
        let plates = [0, 1, 7, 111, 1111, 1650, 9999].map { value in Picture(readout, at: .resting(Cardinal(UInt(value)))) }
            .map { picture -> Picture.Element? in
                guard case .group(let placed) = picture.elements.first else { return nil }
                return placed.content.elements.first
            }
        #expect(plates.allSatisfy { $0 != nil && $0 == plates[0] })
        #expect(Picture(readout, at: .hidden) == .empty)
        #expect(Picture(readout, at: .init(count: 3, light: 0)) == .empty)
    }

    @Test func `a readout's plate is the one its drawing lays, under the transform it is drawn in at a moment`() throws {
        let readout = try Self.readout(Fonts.sans)
        let plate = readout.plate
        #expect(plate.urx.underlying == 400 && plate.lly.underlying == 20 && plate.ury.underlying == 80)
        let style = readout.style.plate
        for moment in [Titling.Readout.Moment.resting(66), .init(count: 1649, shown: 0.5), .init(count: 66, shown: 1.05, light: 0.5)] {
            let picture = Picture(readout, at: moment)
            let drawn = if case .layer(let layer) = picture.elements.first { layer.content } else { picture }
            guard case .group(let placed) = drawn.elements.first else {
                Issue.record("a readout is drawn in one group")
                continue
            }
            #expect(placed.transform == readout.transform(at: moment))
            #expect(Swift.Array(placed.content.elements.prefix(1)) == style.surface.elements(plate, corners: style.corners))
        }
        let middle = Picture.Plane.Point<2>([(plate.llx.underlying + plate.urx.underlying) / 2, 50])
        let still = readout.transform(at: .init(count: 66, shown: 0.5)).applied(to: Vector([middle[0], middle[1]]))
        #expect(Swift.abs(still[0] - middle[0]) < 1e-9 && Swift.abs(still[1] - middle[1]) < 1e-9)
    }

    @Test func `a readout's accent mixes its colours by heat in Oklab, then toward its finish`() throws {
        let style = try Self.readout(Fonts.sans).style
        let near = { (first: Picture.Color, second: Picture.Color) in
            Swift.abs(first.red - second.red) < 1e-4 && Swift.abs(first.green - second.green) < 1e-4
                && Swift.abs(first.blue - second.blue) < 1e-4
        }
        #expect(near(style.lit(heat: 0, finished: 0), .white))
        #expect(near(style.lit(heat: 1, finished: 0), Picture.Color(hex: 0xFF0000)))
        #expect(style.lit(heat: 0.5, finished: 0) == Picture.Color.white.interpolated(inOklabTo: Picture.Color(hex: 0xFF0000), at: 0.5))
        #expect(style.lit(heat: 0.5, finished: 1) == Picture.Color(hex: 0x0000FF))
    }

    @Test func `a caption's plate centers the whole line on its place, its last baseline through it`() throws {
        let caption = try Titling.Caption(
            .init(.label("note:", Picture.Color(hex: 0x00FFFF)), "declared here"),
            at: Picture.Plane.Point<2>([500, 400]),
            anchor: .center,
            style: .init(
                transcript: Self.transcript(Fonts.mono),
                plate: .init(surface: .fill(Picture.Color(gray: 0, alpha: 0.9)), corners: .circular(8)),
                ascent: 16,
                descent: 5,
                horizontal: 16,
                vertical: 12,
                rise: 20
            )
        )
        let plate = caption.plate
        let width = caption.transcript.width
        #expect(Swift.abs((plate.llx.underlying + plate.urx.underlying) / 2 - 500) < 1e-9)
        #expect(Swift.abs(plate.urx.underlying - plate.llx.underlying - width - 32) < 1e-9)
        #expect(plate.lly.underlying == 400 - 16 - 12)
        #expect(plate.ury.underlying == 400 + 5 + 12)
        #expect(Picture(caption, at: .hidden) == .empty)
        #expect(Picture(caption, at: .resting).elements.count == 3)
    }

    @Test func `a slot runs from its above sizes over a baseline to its below sizes under it`() {
        let (top, bottom) = Titling.Slot(above: 0.75, below: 0.25).span(baseline: 100, size: 40)
        #expect(top == 70 && bottom == 110)
    }

    @Test func `a title's run without a colour takes the ink's`() throws {
        let ink = Picture.Ink(font: Fonts.sans, size: 20, color: .white, tracking: 0.5)
        let title = try Titling.Title(
            ["AB"],
            at: Picture.Plane.Point<2>([0, 100]),
            anchor: .leading,
            style: .init(ink: ink, runs: [.init(rise: 0, grow: 0, fade: 1)])
        )
        #expect(title.letters(at: .resting(2)).map(\.color) == [.white, .white])
    }

    @Test func `a readout's plate of glass is a pane over the plate, inside its turn and growth`() throws {
        let readout = try Self.readout(Fonts.sans, surface: Self.glassy)
        let pane = try #require(Self.pane(in: Picture(readout, at: .resting(66))))
        #expect(pane.glass == Self.glass)
        guard case .rectangle(let frame, let radius) = pane.region else {
            Issue.record("circular corners make a rounded rectangle")
            return
        }
        #expect(radius == 10 && frame.urx.underlying == 400 && frame.lly.underlying == 20 && frame.ury.underlying == 80)
    }

    @Test func `a caption's plate of glass is a pane over its plate with its corners`() throws {
        let caption = try Titling.Caption(
            .init(.label("note:", Picture.Color(hex: 0x00FFFF)), "declared here"),
            at: Picture.Plane.Point<2>([500, 400]),
            anchor: .center,
            style: .init(
                transcript: Self.transcript(Fonts.mono),
                plate: .init(surface: Self.glassy, corners: .capsule),
                ascent: 16,
                descent: 5,
                horizontal: 16,
                vertical: 12,
                rise: 20
            )
        )
        let pane = try #require(Self.pane(in: Picture(caption, at: .resting)))
        #expect(pane.region == .capsule(caption.plate))
        #expect(pane.glass == Self.glass)
    }

    @Test func `a headline line's drift moves it across by that much at that moment and no drift draws it where it stands`() throws {
        let headline = try Titling.Headline(
            [.init("A CIRCLE."), .init("FOR NOW", offset: 12)],
            at: Picture.Plane.Point<2>([500, 300]),
            style: .init(
                ink: .init(font: Fonts.sans, size: 100, color: .white),
                second: .black,
                measure: 640,
                pitch: 0.9,
                rise: 0.95,
                slot: .init(above: 0.8, below: 0.1),
                span: 1000
            )
        )
        let still = headline.placements(at: .resting(2))
        let drifting = headline.placements(at: .init([.init(risen: 1, drift: -30), .init(risen: 1, drift: 45)]))
        #expect(drifting[0].point == Picture.Plane.Point<2>([still[0].point[0] - 30, still[0].point[1]]))
        #expect(drifting[1].point == Picture.Plane.Point<2>([still[1].point[0] + 45, still[1].point[1]]))
        #expect(drifting.map(\.slot) == still.map(\.slot))
        #expect(Picture(headline, at: .init([.init(risen: 1, drift: 0), .resting])) == Picture(headline, at: .resting(2)))
    }

    @Test func `a readout and a caret without a glow are drawn with fewer elements`() throws {
        let glowing = try Self.readout(Fonts.sans)
        var style = glowing.style
        style.glow = nil
        let plain = try Titling.Readout("FRAME", of: "/ ", total: 1650, at: Picture.Plane.Point<2>([400, 20]), anchor: .trailing, style: style)
        let count = { (readout: Titling.Readout) -> Int in
            guard case .group(let placed) = Picture(readout, at: .resting(66)).elements.first else { return 0 }
            return placed.content.elements.count
        }
        #expect(count(plain) < count(glowing))

        var typed = Self.transcript(Fonts.mono)
        let drawn = { (style: Titling.Transcript.Style) throws -> Int in
            let transcript = try Titling.Transcript([.init(.plain, "done")], at: Picture.Plane.Point<2>([10, 40]), style: style)
            return Picture(transcript, at: .init([.init(typed: 1, caret: 1)])).elements.count
        }
        let lit = try drawn(typed)
        typed.caret.glow = nil
        #expect(try drawn(typed) < lit)
    }
}
