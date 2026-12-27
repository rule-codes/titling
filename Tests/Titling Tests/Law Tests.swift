import Picture
import Testing

@testable import Titling

@Suite struct `Law Tests` {
    typealias Tests = `Graphics Tests`

    static func shapes(_ picture: Picture) -> [Picture.Shape] {
        picture.elements.flatMap { element -> [Picture.Shape] in
            switch element {
            case .shape(let shape): [shape]
            case .group(let group): shapes(group.content)
            case .layer(let layer): shapes(layer.content)
            default: []
            }
        }
    }

    @Test func `the caret stands in the cell after the last standing glyph, on the row the next one goes to`() throws {
        let style = Tests.transcript(Fonts.mono, columns: 10)
        let transcript = try Titling.Transcript([.init(.prompt(">"), "one two three")], at: Picture.Plane.Point<2>([10, 40]), style: style)
        let advance = transcript.advance
        #expect(advance == 12)
        let count = 13
        for (k, row, cell) in [(0, 0, 0), (2, 0, 2), (5, 0, 5), (8, 1, 0), (13, 1, 5)] {
            let picture = Picture(transcript, at: .init([.init(typed: Double(k) / Double(count), caret: 1)]))
            let caret = try #require(Self.shapes(picture).last { $0.fill == .init(.solid(style.caret.color)) })
            let box = try #require(caret.path.boundingBox)
            #expect(box.llx.underlying == 10 + Double(2 + cell) * advance + style.caret.left, "\(k)")
            #expect(box.ury.underlying == 40 + Double(row) * style.leading + style.caret.bottom, "\(k)")
        }
    }

    @Test func `as a headline opens its first line goes from alone, capitals centered, to its place in the block`() throws {
        let headline = try Titling.Headline(
            [.init("ONE"), .init("TWO")],
            at: Picture.Plane.Point<2>([500, 300]),
            region: Picture.Plane.Path(Picture.Plane.Rectangle(llx: 0, lly: 0, urx: 500, ury: 600)),
            style: .init(
                ink: .init(font: Fonts.sans, size: 100, color: .white),
                second: .black,
                measure: 10_000,
                pitch: 1.2,
                rise: 1,
                slot: .init(above: 1, below: 0.3),
                span: 1000
            )
        )
        let cap = 70.0
        let alone = headline.placements(at: .init([.resting], opened: 0))
        #expect(Swift.abs(alone[0].point[1] - (300 + cap / 2)) < 1e-9)
        let open = headline.placements(at: .resting(2))
        #expect(Swift.abs(open[0].point[1] - (300 + (cap - 120) / 2)) < 1e-9)
        #expect(Swift.abs(open[1].point[1] - open[0].point[1] - 120) < 1e-9)
        let half = headline.placements(at: .init([.resting], opened: 0.5))
        #expect(Swift.abs(half[0].point[1] - (alone[0].point[1] + open[0].point[1]) / 2) < 1e-9)
        guard case .group(let line) = Picture(headline, at: .resting(1)).elements.first,
            case .group(let inked) = line.content.elements.last
        else {
            Issue.record("a line is a slotted group, its second ink a group clipped to the region")
            return
        }
        #expect(inked.clip == Picture.Clip(Picture.Plane.Path(Picture.Plane.Rectangle(llx: 0, lly: 0, urx: 500, ury: 600))))
        #expect(Self.shapes(inked.content).first?.fill == .init(.solid(.black)))
    }

    @Test func `a caption rises from its rise below its place as it rises`() throws {
        let caption = try Titling.Caption(
            .init(.plain, "declared"),
            at: Picture.Plane.Point<2>([500, 400]),
            anchor: .leading,
            style: .init(
                transcript: Tests.transcript(Fonts.mono),
                plate: .init(surface: .fill(.black), corners: .circular(8)),
                ascent: 16,
                descent: 5,
                horizontal: 16,
                vertical: 12,
                rise: 20
            )
        )
        #expect(caption.plate.llx.underlying == 500 - 16)
        guard case .group(let lowered) = Picture(caption, at: .init(shown: 1, risen: 0.25)).elements.first else {
            Issue.record("a caption not yet risen is lowered in a group")
            return
        }
        #expect(lowered.transform == .translation(x: 0, y: 15))
        #expect(lowered.content == Picture(caption, at: .resting))
    }

    @Test func `a subtitle sets each line in rows centered on its place, the last row on its baseline`() throws {
        let style = Titling.Subtitle.Style(
            ink: .init(font: Fonts.sans, size: 100, color: .black),
            measure: 700,
            leading: 1.2,
            rows: 3,
            least: 0.5,
            opacity: 0.9,
            rise: 0.07,
            blur: (whole: 0.4, coming: 3),
            blend: .multiply,
            ascent: 0.95,
            band: nil
        )
        let subtitle = try Titling.Subtitle([["one", "two", "three", "four"], ["five"]], at: Picture.Plane.Point<2>([500, 900]), style: style)
        #expect(subtitle.words.map(\.line) == [0, 0, 0, 0, 1])
        #expect(subtitle.words.map(\.index) == [0, 1, 2, 3, 0])
        for line in 0..<2 {
            let words = subtitle.words.filter { $0.line == line }
            #expect(words.map(\.baseline).max() == 900)
            for baseline in Set(words.map(\.baseline)) {
                let row = words.filter { $0.baseline == baseline }
                let first = try #require(row.first)
                let last = try #require(row.last)
                #expect(Swift.abs((first.x + last.x + last.text.width) / 2 - 500) < 1e-9)
            }
        }
        #expect(Picture(subtitle, at: .hidden).elements.isEmpty)
        #expect(Picture(subtitle, at: .resting(5)).elements.count == 5)
    }

    @Test func `the count standing at a share is the greatest whose own share is not above it`() {
        for count in [1, 2, 3, 7, 10, 49, 1000] as [Cardinal] {
            let whole = Int(bitPattern: count)
            for number in 0...whole {
                #expect(Titling.standing(Double(number) / Double(whole), of: count) == Cardinal(UInt(number)))
            }
        }
        #expect(Titling.standing(0.5, of: 3) == 1)
        #expect(Titling.standing((5.0 / 6).nextDown, of: 6) == 4)
        #expect(Titling.standing(0.5, of: .zero) == .zero)
        #expect(Titling.standing(-1, of: 3) == .zero)
        #expect(Titling.standing(.nan, of: 3) == .zero)
        #expect(Titling.standing(2, of: 3) == 3)
        #expect(Titling.standing(2, of: .max) == .max)
        #expect(Titling.standing(1, of: .max) == .max)
        #expect(Titling.standing((1.0).nextDown, of: .max) < .max)
        #expect(Titling.standing(0.5, of: .max) == Cardinal(UInt(1) << 63))
        #expect(Titling.standing((1.0).nextDown, of: Cardinal(UInt(Int.max))) < Cardinal(UInt(Int.max)))
    }

    @Test func `a row's standing glyphs are the count less those before it, from none to all, for any count`() throws {
        let text = try Tests.transcript(Fonts.mono).typed.text("ABCD")
        let row = Titling.Transcript.Row(start: 3, text: text)
        #expect(([0, 3, 4, 6, 7, 9, .max] as [Cardinal]).map { row.standing($0) } == [0, 0, 1, 3, 4, 4, 4])
        #expect(row.path(standing: 0).subpaths.isEmpty)
        #expect(row.path(standing: 2).subpaths == Array(row.paths.prefix(2).flatMap(\.subpaths)))
        #expect(row.path(standing: .max) == Picture.Plane.Path(text.path))
        let far = Titling.Transcript.Row(start: .max, text: text)
        #expect(far.standing(Cardinal(UInt(Int.max))) == .zero)
    }

    @Test func `a line not yet shown draws nothing, whatever its other parts do`() throws {
        let transcript = try Titling.Transcript([.init(.prompt(">"), "one")], at: Picture.Plane.Point<2>([10, 40]), style: Tests.transcript(Fonts.mono))
        #expect(Picture(transcript, at: .init([.init(shown: 0, caret: 1)])) == .empty)
    }
}
