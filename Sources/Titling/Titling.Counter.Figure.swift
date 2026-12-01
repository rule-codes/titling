public import Picture

extension Titling.Counter {
    /// One character a counter may show: its outline about its own origin, y down, and its advance.
    struct Figure: Sendable {
        let outline: Picture.Plane.Path
        let advance: Double
    }
}
