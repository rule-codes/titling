public import Picture

public enum Titling {}

extension Titling {
    public static func standing(_ share: Double, of count: Cardinal) -> Cardinal {
        guard share > 0, count > .zero else { return .zero }
        guard share < 1 else { return count }
        guard let whole = Int(exactly: UInt(count)) else { return Cardinal(UInt(share * Double(UInt(count)))) }
        let guess = Int((share * Double(whole)).rounded(.down))
        let lower = Double(guess) / Double(whole) > share ? guess - 1 : guess
        let upper = lower + 1
        return Cardinal(UInt(bitPattern: Double(upper) / Double(whole) <= share ? upper : lower))
    }

    static func recurring<Element, Value>(_ row: Ordinal, in elements: [Element], _ value: (borrowing Element) -> Value) -> Value? {
        elements.isEmpty ? nil : value(elements[Int(UInt(bitPattern: Int(bitPattern: row)) % UInt(elements.count))])
    }

    static func recurring<Element>(_ row: Ordinal, in elements: [Element]) -> Element? {
        recurring(row, in: elements) { copy $0 }
    }
}
