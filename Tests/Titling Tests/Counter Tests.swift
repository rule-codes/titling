import Picture
import Testing

@testable import Titling

@Suite struct `Counter Tests` {
    static let ink = Picture.Ink(font: Fonts.sans, size: 30, color: .white, tracking: 0.05)

    static func counter(
        _ characters: Swift.String = ":",
        anchor: Direction::Direction.Horizontal.Alignment = .trailing,
        figures: Typesetting.Figures = .cells(.init(punctuation: 0.5))
    ) throws -> Titling.Counter {
        try Titling.Counter(characters, at: Picture.Plane.Point<2>([300, 80]), anchor: anchor, style: .init(ink: ink, figures: figures))
    }

    /// The outline `Typesetting.Text` sets a string in, each glyph turned y down and moved to its origin.
    static func set(_ string: Swift.String, figures: Typesetting.Figures) throws -> Picture.Plane.Path {
        let text = try Typesetting.Text(string, font: ink.font, size: ink.size, tracking: ink.tracking, figures: figures)
        return Picture.Plane.Path(
            subpaths: text.glyphs.flatMap { glyph in
                Picture.Plane.Path(glyph.outline).transformed(by: .translation(Vector([glyph.origin[0], 0.0]))).subpaths
            }
        )
    }

    @Test func `each character stands where Typesetting sets it in the same ink and figures`() throws {
        for figures in [Typesetting.Figures.tabular, .cells(.init(punctuation: 0.5))] {
            let counter = try Self.counter(figures: figures)
            for reading in ["0", "1:05", "59:59", "120:00", "7"] {
                #expect(counter.path(of: reading) == (try Self.set(reading, figures: figures)), "\(reading)")
                #expect(counter.width(of: reading) == (try Typesetting.Text(reading, font: Self.ink.font, size: Self.ink.size, tracking: Self.ink.tracking, figures: figures)).width)
            }
        }
    }

    @Test func `readings of as many digits are as wide, so a counter anchored at its right end keeps its digits still`() throws {
        let counter = try Self.counter()
        let widths = ["0:00", "1:11", "4:07", "9:59"].map { counter.width(of: $0) }
        #expect(Set(widths).count == 1)
        #expect(counter.start(of: "1:11") == 300 - widths[0])
        #expect(counter.width(of: "10:00") > widths[0])
        let left = try Self.counter(anchor: .leading)
        #expect(left.start(of: "10:00") == 300)
        let middle = try Self.counter(anchor: .center)
        #expect(middle.start(of: "9:59") == 300 - widths[0] / 2)
    }

    @Test func `proportional figures are set tabular, and a character it was not made with takes no room`() throws {
        let proportional = try Self.counter("", figures: .proportional)
        let tabular = try Self.counter("", figures: .tabular)
        #expect(proportional.path(of: "1290") == tabular.path(of: "1290"))
        #expect(tabular.path(of: "12:90") == tabular.path(of: "1290"))
        #expect(tabular.width(of: "a") == 0)
    }

    @Test func `a counter is its reading filled in its ink on the baseline through its place, faded as it shows`() throws {
        let counter = try Self.counter()
        #expect(Picture(counter, at: .hidden) == .empty)
        #expect(Picture(counter, at: .resting("")) == .empty)
        let whole = Picture(counter, at: .resting("1:05"))
        let move = Picture.Transform.translation(x: counter.start(of: "1:05"), y: 80)
        #expect(whole == [.group(Picture.Group([.fill(counter.path(of: "1:05"), .solid(.white))], transform: move))])
        #expect(Picture(counter, at: .init("1:05", shown: 0.5)) == [.layer(Picture.Layer(whole, opacity: 0.5))])
    }
}
