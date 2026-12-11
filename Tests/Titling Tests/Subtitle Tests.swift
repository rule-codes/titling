import Testing

@testable import Titling

@Suite struct `Subtitle Tests` {
    @Test func `no row is wider than the measure where a break more makes every row fit`() {
        #expect(Titling.Subtitle.rows([30, 30, 70, 30], space: 2, measure: 85) == [0..<2, 2..<3, 3..<4])
        #expect(Titling.Subtitle.rows([40, 40, 60], space: 2, measure: 90) == [0..<2, 2..<3])
    }
}
