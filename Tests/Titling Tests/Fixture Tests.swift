import Highlighting
import Picture
import Picture_Test_Support
import Testing
import Timeline

@testable import Titling

/// Each component drawn at a few moments in the in-memory fonts, held to a digest of the picture's canonical
/// bytes recorded from the drawing before the components were reworked: `Picture.digest` of Picture Test Support,
/// FNV-1a of `Picture.Coder`'s bytes.
@Suite struct `Fixture Tests` {
    static let sans = Fonts.sans
    static let mono = Fonts.mono

    static let transcript = Titling.Transcript.Style(
        typed: Picture.Ink(mono, 20),
        said: Picture.Ink(mono, 20, Picture.Color(gray: 0.8)),
        mark: Picture.Ink(mono, 20, Picture.Color(hex: 0xFF0000)),
        leading: 32,
        caret: .init(color: Picture.Color(hex: 0xFF0000), left: 1, right: 1, top: 17, bottom: 5, radius: 1, glow: .init(deviation: 4, strength: 0.5)),
        columns: 16
    )

    static func pictures() throws -> [(Swift.String, Picture)] {
        var drawn: [(Swift.String, Picture)] = []
        let lines: [Titling.Transcript.Line] = [
            .init(.prompt(">"), "swift run film"),
            .init(.label("error:", Picture.Color(hex: 0x00FFFF)), "no such file here\nsecond row"),
            .init(.plain, "done"),
        ]
        let transcript = try Titling.Transcript(lines, at: Picture.Plane.Point<2>([10, 40]), style: Self.transcript)
        drawn.append(("transcript resting", Picture(transcript, at: .init([.resting, .resting, .resting]))))
        drawn.append(("transcript typing", Picture(transcript, at: .init([.resting, .init(shown: 0.7, marked: 0.5, typed: 0.6, caret: 1)]))))

        let caption = try Titling.Caption(
            .init(.label("note:", Picture.Color(hex: 0x00FFFF)), "declared here"),
            at: Picture.Plane.Point<2>([500, 400]),
            anchor: .center,
            style: .init(
                transcript: Self.transcript,
                plate: .init(surface: .fill(Picture.Color(gray: 0, alpha: 0.9)), corners: .circular(8)),
                ascent: 16,
                descent: 5,
                horizontal: 16,
                vertical: 12,
                rise: 20
            )
        )
        drawn.append(("caption resting", Picture(caption, at: .resting)))
        drawn.append(("caption rising", Picture(caption, at: .init(shown: 0.5, risen: 0.4, line: .init(typed: 0.6, caret: 1)))))

        let subtitle = try Titling.Subtitle(
            [["what", "is", "said", "here", "and", "there"], ["then", "this"]],
            at: Picture.Plane.Point<2>([500, 500]),
            style: .init(
                ink: Picture.Ink(sans, 60, Picture.Color(hex: 0x202020)),
                measure: 400,
                leading: 1.18,
                rows: 3,
                least: 0.6,
                opacity: 0.9,
                rise: 0.07,
                blur: (whole: 0.4, coming: 3),
                blend: .multiply,
                ascent: 0.95,
                band: { top in .shape(Picture.Shape(Picture.Plane.Path(Picture.Plane.Rectangle(llx: 0, lly: .init(top - 30), urx: 1000, ury: 600)), fill: .init(.solid(.white)))) }
            )
        )
        drawn.append(("subtitle resting", Picture(subtitle, at: .resting(8))))
        drawn.append(("subtitle coming", Picture(subtitle, at: .init([1, 0.6, 0.2, 0, 0, 0, 0.5, 1], band: 0.5))))

        let headline = try Titling.Headline(
            [.init("A CIRCLE."), .init("FOR NOW, AND LONGER", offset: 12)],
            at: Picture.Plane.Point<2>([500, 300]),
            region: Picture.Plane.Path(Picture.Plane.Rectangle(llx: 300, lly: 200, urx: 600, ury: 400)),
            style: .init(
                ink: .init(font: sans, size: 400, color: .white),
                second: .black,
                measure: 640,
                pitch: 0.9,
                rise: 0.95,
                slot: .init(above: 0.8, below: 0.1),
                span: 1000
            )
        )
        drawn.append(("headline resting", Picture(headline, at: .init([.resting, .resting]))))
        drawn.append(("headline opening", Picture(headline, at: .init([.init(risen: 0.5), .hidden], opened: 0.3))))
        drawn.append(("headline leaving", Picture(headline, at: .init([.init(risen: 1, gone: 0.4), .init(risen: 0.8)]))))

        let title = try Titling.Title(
            ["AB ", "CD"],
            at: Picture.Plane.Point<2>([600, 400]),
            anchor: .center,
            style: .init(
                ink: .init(font: sans, size: 100, color: .white),
                runs: [
                    .init(color: Picture.Color(hex: 0xFF0000), rise: 0.42, grow: 0, fade: 1.8),
                    .init(color: Picture.Color(hex: 0x0000FF), rise: -0.5, grow: 1.9, fade: 1.2, floor: 0.2),
                ]
            )
        )
        drawn.append(("title resting", Picture(title, at: .resting(5))))
        drawn.append(("title entering", Picture(title, at: .init([0.5, 1.2, 0.1, 0, 1]))))

        let readout = try Titling.Readout(
            "FRAME",
            of: "/ ",
            total: 1650,
            at: Picture.Plane.Point<2>([400, 20]),
            anchor: .trailing,
            style: .init(
                ink: Picture.Ink(sans, 24, Picture.Color(gray: 0.7)),
                accent: [.white, Picture.Color(hex: 0xFF0000)],
                finish: Picture.Color(hex: 0x0000FF),
                plate: .init(surface: .fill(.black), corners: .circular(10), edge: .init(color: .white, pen: 2)),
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
        drawn.append(("readout resting", Picture(readout, at: .resting(66))))
        drawn.append(("readout hot", Picture(readout, at: .init(count: 66, shown: 0.6, heat: 0.4, finished: 0.2, flash: 0.5, light: 0.8))))

        let marquee = try Titling.Marquee(
            ["SHAPE TYPE COLOUR", "MOTION"],
            in: Picture.Plane.Rectangle(llx: 0, lly: 100, urx: 1200, ury: 600),
            style: .init(ink: Picture.Ink(sans, 120), faces: [.filled, .outlined(4)], pitch: 110, gap: 60, rise: 120, slot: .init(above: 0.8, below: 0.1), starts: [0, 37])
        )
        drawn.append(("marquee travelling", Picture(marquee, at: .init(travel: 333, rows: [1, 1, 1, 1, 1]))))
        drawn.append(("marquee rising", Picture(marquee, at: .init(travel: 50, rows: [0.5, 1, 0.2]))))

        return drawn
    }

    static let recorded: [Swift.String: UInt64] = [
        "transcript resting": 18_399_892_610_517_588_385,
        "transcript typing": 17_613_689_102_521_411_452,
        "caption resting": 8_663_411_055_061_686_957,
        "caption rising": 9_400_846_062_105_100_927,
        "subtitle resting": 13_605_573_248_503_377_931,
        "subtitle coming": 5_127_466_404_164_979_075,
        "headline resting": 479_464_835_962_180_950,
        "headline opening": 8_340_130_011_298_099_346,
        "headline leaving": 3_283_536_709_484_178_178,
        "title resting": 16_578_045_973_585_028_761,
        "title entering": 4_792_069_406_912_356_362,
        "readout resting": 18_049_552_745_899_734_824,
        "readout hot": 13_638_266_367_398_673_879,
        "marquee travelling": 8_297_276_169_923_321_202,
        "marquee rising": 33_508_320_786_370_958,
    ]

    @Test func `each component draws the picture recorded for it`() throws {
        for (name, picture) in try Self.pictures() {
            let digest = picture.digest
            #expect(digest != 0, "\(name) is written whole")
            #expect(Self.recorded[name] == digest, "\(name): \(digest)")
        }
    }
}
