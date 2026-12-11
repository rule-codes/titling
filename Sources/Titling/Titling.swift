public import Picture

@frozen public enum Titling {}

extension Titling {
    public static func standing(_ share: Double, of count: Cardinal) -> Cardinal {
        let count = Int(bitPattern: count)
        guard share > 0, count > 0 else { return 0 }
        guard share < 1 else { return Cardinal(UInt(count)) }
        let guess = Int((share * Double(count)).rounded(.down))
        let lower = Double(guess) / Double(count) > share ? guess - 1 : guess
        return Cardinal(UInt(Double(lower + 1) / Double(count) <= share ? lower + 1 : lower))
    }
}
