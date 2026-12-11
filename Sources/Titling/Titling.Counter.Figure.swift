public import Picture

extension Titling.Counter {
    @usableFromInline struct Figure: Sendable {
        let outline: Picture.Plane.Path
        let advance: Double
    }
}
