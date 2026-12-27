import Picture
import Testing

@testable import Titling

@Suite struct `Readout Tests` {
    typealias Tests = `Graphics Tests`

    static let colors = [Picture.Color.white, Picture.Color(hex: 0xFF0000), Picture.Color(hex: 0x00FF00)]

    static func readout(total: Cardinal = 1650, _ change: (inout Titling.Readout.Style) -> Void = { _ in }) throws -> Titling.Readout {
        var style = try Tests.readout(Fonts.sans).style
        change(&style)
        return try Titling.Readout("FRAME", of: "/ ", total: total, at: Picture.Plane.Point<2>([400, 20]), anchor: .trailing, style: style)
    }

    @Test func `heat goes through the accents in turn, cold the first and hot the last`() throws {
        let style = try Self.readout { $0.accent = Self.colors }.style
        for (heat, index) in [(-1.0, 0), (0, 0), (0.5, 1), (1, 2), (7, 2)] {
            #expect(style.lit(heat: heat, finished: 0) == Self.colors[index].interpolated(inOklabTo: Self.colors[index], at: 0), "\(heat)")
        }
        #expect(style.lit(heat: 0.75, finished: 0) == Self.colors[1].interpolated(inOklabTo: Self.colors[2], at: 0.5))
        #expect(style.lit(heat: 0.25, finished: 1) == style.finish)
    }

    @Test func `heat that is no number is not above cold`() throws {
        let style = try Self.readout().style
        #expect(style.lit(heat: .nan, finished: 0) == style.lit(heat: 0, finished: 0))
    }

    @Test func `without accents a readout is lit in its finish`() throws {
        let style = try Self.readout { $0.accent = [] }.style
        #expect(style.lit(heat: 0.3, finished: 0) == style.finish)
    }

    @Test func `the share of a total of nothing is whole, and no share is above whole`() throws {
        #expect(try Self.readout(total: .zero).share(of: .zero) == 1)
        let readout = try Self.readout()
        #expect(readout.share(of: 825) == 0.5)
        #expect(readout.share(of: 3300) == 1)
    }

    @Test func `proportional figures are set tabular in a readout`() throws {
        let proportional = try Self.readout { $0.figures = .proportional }
        let tabular = try Self.readout { $0.figures = .tabular }
        #expect(Picture(proportional, at: .resting(66)) == Picture(tabular, at: .resting(66)))
    }
}
