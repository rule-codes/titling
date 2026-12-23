public import Picture
import Standard_Library_Extensions

extension Titling.Readout {
    @frozen public struct Style {
        public var ink: Picture.Ink

        public var accent: [Picture.Color]

        public var finish: Picture.Color

        public var plate: Picture.Plate

        public var height: Double

        public var inset: Double

        public var baseline: Double

        public var edge: Double

        public var flash: Double

        public var bar: Bar

        public var glow: Picture.Glow?

        public var heat: Heat

        public var grow: Double

        public var fade: Double

        public var figures: Typesetting.Figures

        public init(
            ink: Picture.Ink,
            accent: [Picture.Color],
            finish: Picture.Color,
            plate: Picture.Plate,
            height: Double,
            inset: Double,
            baseline: Double,
            edge: Double,
            flash: Double,
            bar: Bar,
            glow: Picture.Glow?,
            heat: Heat,
            grow: Double,
            fade: Double,
            figures: Typesetting.Figures = .tabular
        ) {
            self.ink = ink
            self.accent = accent
            self.finish = finish
            self.plate = plate
            self.height = height
            self.inset = inset
            self.baseline = baseline
            self.edge = edge
            self.flash = flash
            self.bar = bar
            self.glow = glow
            self.heat = heat
            self.grow = grow
            self.fade = fade
            self.figures = figures
        }
    }
}

extension Titling.Readout.Style {
    public func lit(heat: Double, finished: Double) -> Picture.Color {
        let clamp = { (value: Double) in value.clamped(to: 0...1) }
        guard let last = accent.indices.last else { return finish }
        let place = clamp(heat) * Double(last)
        let low = Swift.min(Int(place.rounded(.down)), last)
        let high = Swift.min(low + 1, last)
        let warm = accent[low].interpolated(inOklabTo: accent[high], at: place - Double(low))
        return warm.interpolated(inSRGBTo: finish, at: clamp(finished))
    }
}

extension Titling.Readout.Style: Swift.Equatable {}
extension Titling.Readout.Style: Swift.Hashable {}
