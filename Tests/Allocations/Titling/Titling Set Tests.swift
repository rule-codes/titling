#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Formatter
    import Picture
    import Standard_Library_Extensions
    import Testing
    import Timeline
    import Titling

    extension Allocations {
        private static let written1: Swift.Double = 1.5
        private static let written2: Byte = Byte(bitPattern: 1)
        private static let written3: [Byte] = [Self.written2]
        private static let written4: ISO.`14496`.`22`.HeadTable = ISO.`14496`.`22`.HeadTable()
        private static let written5: Swift.Int16 = 1
        private static let written6: Swift.UInt16 = 1
        private static let written7: ISO.`14496`.`22`.HheaTable = ISO.`14496`.`22`.HheaTable(
            ascender: Self.written5,
            descender: Self.written5,
            lineGap: Self.written5,
            advanceWidthMax: Self.written6,
            numberOfHMetrics: Self.written6
        )
        private static let written8: ISO.`14496`.`22`.LongHorMetric = ISO.`14496`.`22`.LongHorMetric(advanceWidth: Self.written6, leftSideBearing: Self.written5)
        private static let written9: [ISO.`14496`.`22`.LongHorMetric] = [Self.written8]
        private static let written10: [Swift.Int16] = [Self.written5]
        private static let written11: ISO.`14496`.`22`.HmtxTable = ISO.`14496`.`22`.HmtxTable(
            hMetrics: Self.written9,
            leftSideBearings: Self.written10,
            numberOfHMetrics: Self.written6
        )
        private static let written12: ISO.`14496`.`22`.MaxpTable = ISO.`14496`.`22`.MaxpTable(numGlyphs: Self.written6)
        private static let written13: ISO.`14496`.`22`.PlatformID = ISO.`14496`.`22`.PlatformID.unicode
        private static let written14: Swift.UInt32 = 1
        private static let written15: ISO.`14496`.`22`.EncodingRecord = ISO.`14496`.`22`.EncodingRecord(
            platformID: Self.written13,
            encodingID: Self.written6,
            subtableOffset: Self.written14
        )
        private static let written16: [ISO.`14496`.`22`.EncodingRecord] = [Self.written15]
        private static let written17: [Swift.UInt32: Swift.UInt16] = [Self.written14: Self.written6]
        private static let written18: ISO.`14496`.`22`.CmapTable = ISO.`14496`.`22`.CmapTable(
            version: Self.written6,
            encodingRecords: Self.written16,
            unicodeMapping: Self.written17
        )
        private static let written19: ISO.`14496`.`22`.NameID = ISO.`14496`.`22`.NameID.copyright
        private static let written20: ISO.`14496`.`22`.NameRecord = ISO.`14496`.`22`.NameRecord(
            platformID: Self.written13,
            encodingID: Self.written6,
            languageID: Self.written6,
            nameID: Self.written19,
            length: Self.written6,
            stringOffset: Self.written6
        )
        private static let written21: [ISO.`14496`.`22`.NameRecord] = [Self.written20]
        private static let written22: Swift.String = "a"
        private static let written23: [ISO.`14496`.`22`.NameID: Swift.String] = [Self.written19: Self.written22]
        private static let written24: ISO.`14496`.`22`.NameTable = ISO.`14496`.`22`.NameTable(format: Self.written6, nameRecords: Self.written21, strings: Self.written23)
        private static let written25: ISO.`14496`.`22`.Fixed = ISO.`14496`.`22`.Fixed(integer: Self.written5, fraction: Self.written6)
        private static let written26: Swift.Bool = true
        private static let written27: ISO.`14496`.`22`.PostTable = ISO.`14496`.`22`.PostTable(
            version: Self.written25,
            italicAngle: Self.written1,
            underlinePosition: Self.written5,
            underlineThickness: Self.written5,
            isFixedPitch: Self.written26
        )
        private static let written28: ISO.`14496`.`22`.FontFile = ISO.`14496`.`22`.FontFile(
            data: Self.written3,
            head: Self.written4,
            hhea: Self.written7,
            hmtx: Self.written11,
            maxp: Self.written12,
            cmap: Self.written18,
            name: Self.written24,
            post: Self.written27
        )
        private static let written29: Picture.Color = Picture.Color.black
        private static let written30: Picture.Ink = Picture.Ink(font: Self.written28, size: Self.written1, color: Self.written29)
        private static let written31: Picture.Glow = Picture.Glow(deviation: Self.written1, strength: Self.written1)
        private static let written32: Picture.Glow? = Self.written31
        private static let written33: Titling.Transcript.Style.Caret = Titling.Transcript.Style.Caret(
            color: Self.written29,
            left: Self.written1,
            right: Self.written1,
            top: Self.written1,
            bottom: Self.written1,
            radius: Self.written1,
            glow: Self.written32
        )
        private static let written34: Cardinal = 1
        private static let written35: Cardinal? = Self.written34
        private static let written36: Titling.Transcript.Style = Titling.Transcript.Style(
            typed: Self.written30,
            said: Self.written30,
            mark: Self.written30,
            leading: Self.written1,
            caret: Self.written33,
            columns: Self.written35
        )
        private static let written37: Picture.Surface = Picture.Surface.fill(Self.written29)
        private static let written38: Picture.Corners = Picture.Corners.capsule
        private static let written39: Picture.Plate = Picture.Plate(surface: Self.written37, corners: Self.written38)
        private static let written40: Titling.Transcript.Line.Mark = Titling.Transcript.Line.Mark.plain
        private static let written41: Titling.Transcript.Line = Titling.Transcript.Line(Self.written40, Self.written22)
        private static let written42: Geometry<Swift.Double, Picture.Space>.Point<2> = Geometry<Double, Picture.Space>.Point<2>.zero
        private static let written43: Picture.Plane.Point<2> = Self.written42
        private static let written44: Direction::Direction.Horizontal.Alignment = Direction::Direction.Horizontal.Alignment.leading
        private static let written45: Titling.Caption.Style = Titling.Caption.Style(
            transcript: Self.written36,
            plate: Self.written39,
            ascent: Self.written1,
            descent: Self.written1,
            horizontal: Self.written1,
            vertical: Self.written1,
            rise: Self.written1
        )
        private static let written46: Titling.Counter.Style = Titling.Counter.Style(ink: Self.written30)
        private static let written49: Titling.Slot = Titling.Slot(above: Self.written1, below: Self.written1)
        private static let written50: Titling.Headline.Line = Titling.Headline.Line(Self.written22)
        private static let written51: [Titling.Headline.Line] = [Self.written50]
        private static let written52: Titling.Headline.Style = Titling.Headline.Style(
            ink: Self.written30,
            second: Self.written29,
            measure: Self.written1,
            pitch: Self.written1,
            rise: Self.written1,
            slot: Self.written49,
            span: Self.written1
        )
        private static let written55: Titling.Marquee.Face = Titling.Marquee.Face.filled
        private static let written56: [Titling.Marquee.Face] = [Self.written55]
        private static let written57: [Swift.String] = ["a", "b"]
        private static let written58: Geometry<Swift.Double, Picture.Space>.Orthotope<2> = Geometry<Double, Picture.Space>.Orthotope<2>.unit
        private static let written59: Geometry<Swift.Double, Picture.Space>.Rectangle = Self.written58
        private static let written60: Picture.Plane.Rectangle = Self.written59
        private static let written61: Titling.Marquee.Style = Titling.Marquee.Style(ink: Self.written30, faces: Self.written56, pitch: Self.written1, gap: Self.written1)
        private static let written63: Titling.Passage.Style = Titling.Passage.Style(
            ink: Self.written30,
            second: Self.written29,
            measure: Self.written1,
            leading: Self.written1,
            rule: Self.written29,
            weight: Self.written1,
            drop: Self.written1,
            source: Self.written30,
            gap: Self.written1
        )
        private static let written66: [Picture.Color] = [Self.written29]
        private static let written67: Titling.Readout.Style.Bar = Titling.Readout.Style.Bar(top: Self.written1, height: Self.written1, track: Self.written29)
        private static let written68: Titling.Readout.Style.Heat = Titling.Readout.Style.Heat(edge: Self.written1, glow: Self.written1)
        private static let written69: Titling.Readout.Style = Titling.Readout.Style(
            ink: Self.written30,
            accent: Self.written66,
            finish: Self.written29,
            plate: Self.written39,
            height: Self.written1,
            inset: Self.written1,
            baseline: Self.written1,
            edge: Self.written1,
            flash: Self.written1,
            bar: Self.written67,
            glow: Self.written32,
            heat: Self.written68,
            grow: Self.written1,
            fade: Self.written1
        )
        private static let written71: (whole: Swift.Double, coming: Swift.Double) = (whole: Self.written1, coming: Self.written1)
        private static let written72: W3C.Compositing.BlendMode = W3C.Compositing.BlendMode.normal
        private static let written73: Geometry<Swift.Double, Picture.Space>.Path = Geometry<Double, Picture.Space>.Path.circle(center: Self.written43, radius: Self.written1)
        private static let written74: Picture.Plane.Path = Self.written73
        private static let written75: Picture.Shape = Picture.Shape(Self.written74)
        private static let written76: Picture.Element = Picture.Element.shape(Self.written75)
        private static let written77: Picture.Element? = Self.written76
        private static let written78: [[Swift.String]] = [Self.written57]
        private static let written79: Titling.Subtitle.Style = Titling.Subtitle.Style(
            ink: Self.written30,
            measure: Self.written1,
            leading: Self.written1,
            rows: Self.written34,
            least: Self.written1,
            opacity: Self.written1,
            rise: Self.written1,
            blur: Self.written71,
            blend: Self.written72,
            ascent: Self.written1,
            band: { _ in Self.written77 }
        )
        private static let written80: Titling.Title.Style.Run = Titling.Title.Style.Run(rise: Self.written1, grow: Self.written1, fade: Self.written1)
        private static let written81: [Titling.Title.Style.Run] = [Self.written80]
        private static let written82: Titling.Title.Style = Titling.Title.Style(ink: Self.written30, runs: Self.written81)
        private static let written84: Titling.Transcript.Line = Titling.Transcript.Line(Self.written40, Self.written22)
        private static let written87: [Titling.Transcript.Line] = [Self.written84]
        private static let written88: Rational = 1
        private static let written89: [Rational] = [Self.written88]
        private static let written90: Swift.UInt64 = 1
        private static let written91: Threefry.Key = Threefry.Key(Self.written90, Self.written90)
        private static let written92: Titling.Typing.Cadence = Titling.Typing.Cadence.hand

        @Test
        func `A set title keeps the text it was laid out into`() {
            // CEILING: The counts beyond the values' own arrays are those of Picture.Ink.text.
            Self.record("Titling.Caption.init(_:at:anchor:style:)", expected: 5) {
                do { Benchmark.consume(try Titling.Caption(Self.written41, at: Self.written43, anchor: Self.written44, style: Self.written45)) } catch {}
            }
            Self.record("Titling.Counter.init(_:at:anchor:style:)", expected: 6) {
                do { Benchmark.consume(try Titling.Counter(at: Self.written43, anchor: Self.written44, style: Self.written46)) } catch {}
            }
            Self.record("Titling.Headline.init(_:at:region:style:)", expected: 5) { do { Benchmark.consume(try Titling.Headline(Self.written51, at: Self.written43, style: Self.written52)) } catch {} }
            Self.record("Titling.Marquee.init(_:in:style:)", expected: 4) { do { Benchmark.consume(try Titling.Marquee(Self.written57, in: Self.written60, style: Self.written61)) } catch {} }
            Self.record("Titling.Passage.init(_:marks:source:at:style:)", expected: 5) {
                do { Benchmark.consume(try Titling.Passage(Self.written22, at: Self.written43, style: Self.written63)) } catch {}
            }
            Self.record("Titling.Readout.init(_:of:total:at:anchor:style:)", expected: 5) {
                do { Benchmark.consume(try Titling.Readout(Self.written22, of: Self.written22, total: Self.written34, at: Self.written43, anchor: Self.written44, style: Self.written69)) } catch {}
            }
            Self.record("Titling.Subtitle.init(_:at:style:)", expected: 4) { do { Benchmark.consume(try Titling.Subtitle(Self.written78, at: Self.written43, style: Self.written79)) } catch {} }
            Self.record("Titling.Title.init(_:at:anchor:style:)", expected: 4) {
                do { Benchmark.consume(try Titling.Title(Self.written57, at: Self.written43, anchor: Self.written44, style: Self.written82)) } catch {}
            }
            Self.record("Titling.Transcript.init(_:at:style:)", expected: 4) { do { Benchmark.consume(try Titling.Transcript(Self.written87, at: Self.written43, style: Self.written36)) } catch {} }
        }

        @Test
        func `Typing keeps its instants in one array`() throws {
            Self.record("Titling.Typing.init(_:from:to:weights:)", expected: 1) {
                do { Benchmark.consume(try Titling.Typing(Self.written34, from: Self.written88, to: Self.written88, weights: Self.written89)) } catch {}
            }
            Self.record("Titling.Typing.init(_:key:cadence:from:to:)", expected: 1) {
                do { Benchmark.consume(try Titling.Typing(Self.written22, key: Self.written91, cadence: Self.written92, from: Self.written88, to: Self.written88)) } catch {}
            }
            let typing = try Titling.Typing(Self.written34, from: Self.written88, to: Self.written88, weights: Self.written89)
            Self.record("Titling.Transcript.Line.Moment.init(_:at:blink:)", expected: 0) { Benchmark.consume(Titling.Transcript.Line.Moment(typing, at: Self.written88, blink: Self.written88)) }
            Self.record("Titling.Typing.strokes", expected: 0) { Benchmark.consume(typing.strokes) }
            Self.record("Titling.Typing.standing(at:)", expected: 0) { Benchmark.consume(typing.standing(at: Self.written88)) }
            Self.record("Titling.Typing.share(at:)", expected: 0) { Benchmark.consume(typing.share(at: Self.written88)) }
            Self.record("Titling.Typing.lit(at:blink:)", expected: 0) { Benchmark.consume(typing.lit(at: Self.written88, blink: Self.written88)) }
        }
    }
#endif
