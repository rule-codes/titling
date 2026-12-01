public import Picture

/// Lettering over a film: a caption, a headline, a title whose letters arrive one by one, a wall of moving
/// type, a counter, a readout, and lines of type that are typed in.
///
/// Each piece is a value that holds its structure (its words, its place) and a `Style` that holds every
/// decision of its look, and each is drawn at a `Moment`, its progress values at one instant, by
/// `Picture.init(_:at:)`. A piece keeps no time: the caller's timeline makes the moments.
public enum Titling {}

extension Titling {
    /// How many of n characters stand at a typed share s: the most k with k / n at most s, which is
    /// floor(s · n) taken exactly, so a share made as k / n stands k. A share at or below 0 stands none, and
    /// one at or above 1 stands all.
    public static func standing(_ share: Double, of count: Cardinal) -> Cardinal {
        let count = Int(bitPattern: count)
        guard share > 0, count > 0 else { return 0 }
        guard share < 1 else { return Cardinal(UInt(count)) }
        let guess = Int((share * Double(count)).rounded(.down))
        let lower = Double(guess) / Double(count) > share ? guess - 1 : guess
        return Cardinal(UInt(Double(lower + 1) / Double(count) <= share ? lower + 1 : lower))
    }
}
