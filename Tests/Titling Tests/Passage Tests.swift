import Picture
import Testing

@testable import Titling

@Suite struct `Passage Tests` {
    static func style(measure: Double) -> Titling.Passage.Style {
        .init(
            ink: .init(font: Fonts.sans, size: 100, color: .white),
            second: Picture.Color(hex: 0xFF0000),
            measure: measure,
            leading: 1.5,
            rule: Picture.Color(hex: 0x0000FF),
            weight: 0.05,
            drop: 0.1,
            source: .init(font: Fonts.sans, size: 50, color: .white),
            gap: 2
        )
    }

    @Test func `a row breaks before a word that would end beyond the measure, and a line feed starts a row`() throws {
        let wide = try Self.style(measure: 0).ink.text("AB").width
        let style = Self.style(measure: 1.5 * wide)
        let passage = try Titling.Passage("AB CD\nEF", at: Picture.Plane.Point<2>([40, 200]), style: style)
        #expect(passage.words.map(\.row) == [0, 1, 2])
        #expect(passage.words.allSatisfy { $0.x == 40 })
        #expect(passage.words.map(\.baseline) == [200, 350, 500])
        #expect(passage.last == 500)
        #expect(passage.cite == 700)
        let one = try Titling.Passage("AB CD", at: Picture.Plane.Point<2>([40, 200]), style: Self.style(measure: 3000))
        #expect(one.words.map(\.row) == [0, 0])
        #expect(one.words[1].x > 40 + wide)
    }

    @Test func `a phrase's span is its words in the text, and nil where they do not stand together`() {
        #expect(Titling.Passage.span(of: "c d", in: "a b\nc d e") == 2..<4)
        #expect(Titling.Passage.span(of: "a c", in: "a b c") == nil)
        #expect(Titling.Passage.span(of: "", in: "a") == nil)
    }

    @Test func `a mark's rule is drawn by its share across its rows, and a hidden passage draws nothing`() throws {
        let passage = try Titling.Passage("AB CD EF", marks: [1..<3], at: Picture.Plane.Point<2>([0, 100]), style: Self.style(measure: 1.5 * Self.style(measure: 0).ink.text("AB").width))
        #expect(Picture(passage, at: .hidden) == .empty)
        let stretches = passage.stretches(of: 1..<3)
        #expect(stretches.count == 2)
        #expect(stretches.map(\.baseline) == [250, 400])
        #expect(Picture(passage, at: .init()).elements.count == 3)
        #expect(Picture(passage, at: .init(marks: [0.5])).elements.count == 3 + 2 + 1)
        #expect(Picture(passage, at: .resting(1)).elements.count == 3 + 2 + 2)
    }

    @Test func `a phrase without the punctuation that ends its last word in the text still has its span`() {
        #expect(Titling.Passage.span(of: "b c", in: "a b c, d") == 1..<3)
        #expect(Titling.Passage.span(of: "c d", in: "a b c d.") == 2..<4)
        #expect(Titling.Passage.span(of: "b c", in: "a b, c") == nil)
    }

    @Test func `a mark's rule ends before the punctuation that ends the mark`() throws {
        let passage = try Titling.Passage("AB CD, EF", marks: [0..<2], at: Picture.Plane.Point<2>([0, 100]), style: Self.style(measure: 3000))
        let stretch = try #require(passage.stretches(of: 0..<2).first)
        let comma = passage.words[1]
        #expect(stretch.to == comma.x + (try Self.style(measure: 0).ink.text("CD").width))
        #expect(stretch.to < comma.x + comma.text.width)
    }

    @Test func `no single word is left alone in a last row where the row above can spare one`() {
        #expect(Titling.Passage.rows([10, 10, 10, 10], space: 2, measure: 40) == [0..<2, 2..<4])
        #expect(Titling.Passage.rows([10, 10, 10], space: 2, measure: 25) == [0..<2, 2..<3])
        #expect(Titling.Passage.rows([10, 10, 10, 10, 10, 10], space: 2, measure: 40) == [0..<3, 3..<6])
        #expect(Titling.Passage.rows([], space: 2, measure: 40) == [])
    }

    @Test func `no two short words are left alone in a last row much narrower than the row above`() {
        #expect(Titling.Passage.rows([14, 18, 30, 20, 8, 10], space: 2, measure: 90) == [0..<3, 3..<6])
        #expect(Titling.Passage.rows([14, 18, 30, 20, 16, 14], space: 2, measure: 90) == [0..<4, 4..<6])
        #expect(Titling.Passage.rows([40, 40, 40, 44, 4], space: 2, measure: 90) == [0..<2, 2..<4, 4..<5])
        #expect(Titling.Passage.rows([40, 40, 14, 18, 30, 20, 8, 10], space: 2, measure: 90) == [0..<2, 2..<5, 5..<8])
    }

    @Test func `a source is cited below the passage, and a passage of no words ends at its place`() throws {
        let place = Picture.Plane.Point<2>([40, 200])
        let style = Self.style(measure: 3000)
        let bare = try Titling.Passage("AB", at: place, style: style)
        let cited = try Titling.Passage("AB", source: "CD", at: place, style: style)
        #expect(Picture(cited, at: .resting(0)).elements.count == Picture(bare, at: .resting(0)).elements.count + 1)
        #expect(try Titling.Passage("", at: place, style: style).last == 200)
    }

    @Test func `a mark reaching beyond the words holds only the words there are`() throws {
        let passage = try Titling.Passage("AB CD", at: Picture.Plane.Point<2>([0, 100]), style: Self.style(measure: 3000))
        #expect(passage.stretches(of: 1..<9).map(\.to) == passage.stretches(of: 1..<2).map(\.to))
        #expect(passage.stretches(of: 5..<9).isEmpty)
        #expect(passage.stretches(of: 0..<0).isEmpty)
    }

    @Test func `a phrase longer than what is left of the text has no span`() {
        #expect(Titling.Passage.span(of: "a b", in: "a") == nil)
        #expect(Titling.Passage.span(of: "b", in: "a") == nil)
        #expect(Titling.Passage.span(of: "a", in: "") == nil)
    }

    @Test func `a passage half shown is the whole passage in a layer half clear`() throws {
        let passage = try Titling.Passage("AB CD", at: Picture.Plane.Point<2>([0, 100]), style: Self.style(measure: 3000))
        #expect(Picture(passage, at: .init(shown: 0.5)) == [.layer(Picture.Layer(Picture(passage, at: .init()), opacity: 0.5))])
    }

    @Test func `the row above keeps its last word where the last row would become the wider`() {
        #expect(Titling.Passage.rows([1, 1, 30, 2, 3], space: 2, measure: 37) == [0..<3, 3..<5])
        #expect(Titling.Passage.rows([1, 1, 30, 2], space: 2, measure: 37) == [0..<2, 2..<4], "a last word alone takes one all the same")
    }

    @Test func `a passage, a mark and a source are drawn from above a thousandth on`() throws {
        let passage = try Titling.Passage("AB", marks: [0..<1], source: "CD", at: Picture.Plane.Point<2>([0, 100]), style: Self.style(measure: 3000))
        #expect(Picture(passage, at: .init(shown: 0.001)) == .empty)
        #expect(Picture(passage, at: .init(marks: [0.001], source: 0.001)) == Picture(passage, at: .init(marks: [0], source: 0)))
    }
}
