import Picture
import Picture_Test_Support
import Testing

@testable import Titling

@Suite struct `Subtitle Tests` {
    @Test func `no row is wider than the measure where a break more makes every row fit`() {
        #expect(Titling.Subtitle.rows([30, 30, 70, 30], space: 2, measure: 85) == [0..<2, 2..<3, 3..<4])
        #expect(Titling.Subtitle.rows([40, 40, 60], space: 2, measure: 90) == [0..<2, 2..<3])
    }

    @Test func `words shrink until a line fits its rows`() throws {
        let style = Titling.Subtitle.Style(
            ink: Picture.Ink(Fonts.sans, 100, .white),
            measure: 250,
            leading: 1.2,
            rows: 1,
            least: 0.2,
            opacity: 1,
            rise: 0,
            blur: (whole: 0, coming: 0),
            blend: .multiply,
            ascent: 1,
            band: { _ in .shape(Picture.Shape(Picture.Plane.Path(Picture.Plane.Rectangle(llx: 0, lly: 0, urx: 1, ury: 1)), fill: .init(.solid(.white)))) }
        )
        let subtitle = try Titling.Subtitle([["WORDS", "THAT", "SHRINK"]], at: Picture.Plane.Point<2>([500, 500]), style: style)
        #expect(Set(subtitle.words.map(\.baseline)).count == 1)
        #expect(subtitle.words.allSatisfy { $0.size < 100 })
    }

    static func style(measure: Double, rows: Cardinal, least: Double) -> Titling.Subtitle.Style {
        .init(
            ink: Picture.Ink(Fonts.sans, 100, .white),
            measure: measure,
            leading: 1.2,
            rows: rows,
            least: least,
            opacity: 1,
            rise: 0,
            blur: (whole: 0, coming: 0),
            blend: .multiply,
            ascent: 1,
            band: nil
        )
    }

    @Test func `where the measure is nothing each word stands on a row of its own`() throws {
        #expect(Titling.Subtitle.rows([30, 40, 50], space: 2, measure: 0) == [0..<1, 1..<2, 2..<3])
        #expect(Titling.Subtitle.rows([30, 40, 50], space: 2, measure: .leastNonzeroMagnitude) == [0..<1, 1..<2, 2..<3])
        #expect(Titling.Subtitle.rows([30, 40, 50], space: 2, measure: .infinity) == [0..<3])
        #expect(Titling.Subtitle.rows([], space: 2, measure: 85) == [])
        let subtitle = try Titling.Subtitle([["ONE", "TWO"]], at: Picture.Plane.Point<2>([500, 500]), style: Self.style(measure: 0, rows: 2, least: 0.5))
        #expect(subtitle.words.map(\.baseline) == [380, 500])
        #expect(subtitle.words.map(\.size) == [100, 100])
    }

    @Test func `a line shrinks no further once it is below its least size`() throws {
        let subtitle = try Titling.Subtitle([["ONE", "TWO"]], at: Picture.Plane.Point<2>([500, 500]), style: Self.style(measure: 1, rows: 1, least: 0.85))
        #expect(subtitle.words.map(\.size) == [81, 81])
        let least = try Titling.Subtitle([["ONE", "TWO"]], at: Picture.Plane.Point<2>([500, 500]), style: Self.style(measure: 1, rows: 1, least: 1))
        #expect(least.words.map(\.size) == [90, 90])
    }

    @Test func `a line that fits at no size, for want of a measure or of a row, keeps its size`() throws {
        for style in [Self.style(measure: 0, rows: 1, least: 0), Self.style(measure: 700, rows: .zero, least: 0)] {
            let subtitle = try Titling.Subtitle([["ONE", "TWO"]], at: Picture.Plane.Point<2>([500, 500]), style: style)
            #expect(subtitle.words.map(\.size) == [100, 100])
        }
    }
}
