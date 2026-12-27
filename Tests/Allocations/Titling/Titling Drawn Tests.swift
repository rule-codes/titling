#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Picture
    import Testing
    import Titling

    extension Allocations {
        static let font: ISO.`14496`.`22`.FontFile = {
            let box: [UInt8] = [
                0, 1, 0, 0, 0, 0, 0, 0, 0, 0,
                0, 3,
                0, 0,
                1, 1, 1, 1,
                0, 0, 1, 144, 0, 0, 254, 112,
                0, 0, 0, 0, 2, 188, 0, 0,
            ]
            return ISO.`14496`.`22`.FontFile(
                data: [],
                head: ISO.`14496`.`22`.HeadTable(unitsPerEm: 1000),
                hhea: ISO.`14496`.`22`.HheaTable(ascender: 800, descender: -200, lineGap: 100, advanceWidthMax: 500, numberOfHMetrics: 3),
                hmtx: ISO.`14496`.`22`.HmtxTable(
                    hMetrics: [
                        ISO.`14496`.`22`.LongHorMetric(advanceWidth: 500, leftSideBearing: 0),
                        ISO.`14496`.`22`.LongHorMetric(advanceWidth: 500, leftSideBearing: 0),
                        ISO.`14496`.`22`.LongHorMetric(advanceWidth: 300, leftSideBearing: 0),
                    ],
                    leftSideBearings: [],
                    numberOfHMetrics: 3
                ),
                maxp: ISO.`14496`.`22`.MaxpTable(numGlyphs: 3),
                cmap: ISO.`14496`.`22`.CmapTable(version: 0, encodingRecords: [], unicodeMapping: [0x41: 1, 0x20: 2]),
                name: ISO.`14496`.`22`.NameTable(format: 0, nameRecords: [], strings: [:]),
                post: ISO.`14496`.`22`.PostTable(
                    version: ISO.`14496`.`22`.Fixed(integer: 3, fraction: 0),
                    italicAngle: 0,
                    underlinePosition: -100,
                    underlineThickness: 50,
                    isFixedPitch: false
                ),
                loca: ISO.`14496`.`22`.LocaTable(offsets: [0, 0, UInt32(box.count), UInt32(box.count)]),
                glyf: ISO.`14496`.`22`.GlyfTable(data: box.map(Byte.init(_:)), tableOffset: 0)
            )
        }()

        private static let place = Picture.Plane.Point<2>([400, 300])
        private static let ink = Picture.Ink(font: font, size: 40, color: .white)
        private static let slot = Titling.Slot(above: 1, below: 0.3)
        private static let words = "AA A AAA AA A AAAA"

        @Test
        func `A title's letters and a headline's placements are drawn from what was set once`() throws {
            let run = Titling.Title.Style.Run(rise: 0.4, grow: 1, fade: 1)
            let title = try Titling.Title(["AA ", "A", "AA"], at: Self.place, anchor: .center, style: .init(ink: Self.ink, runs: [run, run]))
            let entering = Titling.Title.Moment([0.5, 1, 1, 0.2, 1, 1])
            Self.record("Titling.Title.letters(at:)", expected: 15) { Benchmark.consume(title.letters(at: entering)) }
            Self.record("Picture.init(_: Titling.Title, at: Titling.Title.Moment)", expected: 55) { Benchmark.consume(Picture(title, at: entering)) }
            let style = Titling.Headline.Style(ink: Self.ink, second: .black, measure: 900, pitch: 1.2, rise: 1, slot: Self.slot, span: 1000)
            let headline = try Titling.Headline([.init("AA A"), .init("AAA")], at: Self.place, style: style)
            let resting = Titling.Headline.Moment.resting(2)
            Self.record("Titling.Headline.placements(at:)", expected: 7) { Benchmark.consume(headline.placements(at: resting)) }
            Self.record("Picture.init(_: Titling.Headline, at: Titling.Headline.Moment)", expected: 46) { Benchmark.consume(Picture(headline, at: resting)) }
        }

        @Test
        func `A marquee's rows and offsets are reckoned without an allocation`() throws {
            let frame = Picture.Plane.Rectangle(llx: 0, lly: 100, urx: 600, ury: 300)
            let marquee = try Titling.Marquee(["AA A", "AAA"], in: frame, style: .init(ink: Self.ink, faces: [.filled, .outlined(2)], pitch: 60, gap: 30, starts: [0, 7]))
            let moment = Titling.Marquee.Moment(travel: 33, rows: [1, 1, 1, 1])
            Self.record("Titling.Marquee.rows", expected: 0) { Benchmark.consume(marquee.rows) }
            Self.record("Titling.Marquee.unit(row:)", expected: 0) { Benchmark.consume(marquee.unit(row: 1)) }
            Self.record("Titling.Marquee.offset(row:travel:)", expected: 0) { Benchmark.consume(marquee.offset(row: 1, travel: 33)) }
            Self.record("Picture.init(_: Titling.Marquee, at: Titling.Marquee.Moment)", expected: 149) { Benchmark.consume(Picture(marquee, at: moment)) }
        }

        @Test
        func `A passage's marks are drawn over its words`() throws {
            let style = Titling.Passage.Style(ink: Self.ink, second: .black, measure: 200, leading: 1.5, rule: .black, weight: 0.05, drop: 0.1, source: Self.ink, gap: 2)
            let passage = try Titling.Passage(Self.words, marks: [1..<4], at: Self.place, style: style)
            let resting = Titling.Passage.Moment.resting(1)
            Self.record("Titling.Passage.stretches(of:)", expected: 2) { Benchmark.consume(passage.stretches(of: 1..<5)) }
            Self.record("Picture.init(_: Titling.Passage, at: Titling.Passage.Moment)", expected: 126) { Benchmark.consume(Picture(passage, at: resting)) }
        }

        @Test
        func `A readout is drawn from the line set once`() throws {
            let style = Titling.Readout.Style(
                ink: Self.ink,
                accent: [.white, .black],
                finish: .white,
                plate: .init(surface: .fill(.black), corners: .circular(10)),
                height: 60,
                inset: 16,
                baseline: 34,
                edge: 0.2,
                flash: 0.5,
                bar: .init(top: 44, height: 4, track: .white),
                glow: nil,
                heat: .init(edge: 0.5, glow: 0.5),
                grow: 0.4,
                fade: 3
            )
            let readout = try Titling.Readout("AA", of: "A ", total: 1650, at: Self.place, anchor: .trailing, style: style)
            Self.record("Titling.Readout.Style.lit(heat:finished:)", expected: 0) { Benchmark.consume(style.lit(heat: 0.4, finished: 0.1)) }
            Self.record("Picture.init(_: Titling.Readout, at: Titling.Readout.Moment)", expected: 46) { Benchmark.consume(Picture(readout, at: .resting(66))) }
        }

        @Test
        func `A transcript's rows stand and are drawn from the paths set once`() throws {
            let caret = Titling.Transcript.Style.Caret(color: .white, left: 1, right: 1, top: 17, bottom: 5, radius: 1, glow: nil)
            let style = Titling.Transcript.Style(typed: Self.ink, said: Self.ink, mark: Self.ink, leading: 50, caret: caret, columns: 10)
            let transcript = try Titling.Transcript([.init(.prompt("A"), Self.words), .init(.plain, "AA")], at: Self.place, style: style)
            let moment = Titling.Transcript.Moment([.init(typed: 0.6, caret: 1), .resting])
            let row = Titling.Transcript.Row(start: 3, text: try Self.ink.text(Self.words))
            Self.record("Titling.Transcript.rows", expected: 0) { Benchmark.consume(transcript.rows) }
            Self.record("Titling.Transcript.width", expected: 0) { Benchmark.consume(transcript.width) }
            Self.record("Titling.Transcript.Row.standing(_:)", expected: 0) { Benchmark.consume(row.standing(9)) }
            Self.record("Titling.Transcript.Row.path(standing:)", expected: 4) { Benchmark.consume(row.path(standing: 9)) }
            Self.record("Picture.init(_: Titling.Transcript, at: Titling.Transcript.Moment)", expected: 63) { Benchmark.consume(Picture(transcript, at: moment)) }
        }
    }
#endif
