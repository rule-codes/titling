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
}
