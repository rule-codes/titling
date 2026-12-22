public import Picture
import Standard_Library_Extensions

extension Titling.Transcript {
    @frozen public struct Row {
        public let start: Int
        public let text: Typesetting.Text
        public let paths: [Picture.Plane.Path]

        public init(start: Cardinal, text: Typesetting.Text) {
            self.start = Int(bitPattern: start)
            self.text = text
            self.paths = text.glyphs.map { Picture.Plane.Path($0.path) }
        }
    }
}

extension Titling.Transcript.Row {
    public func standing(_ count: Cardinal) -> Cardinal {
        let count = Int(bitPattern: count)
        return Cardinal(UInt((count - start).clamped(to: 0...paths.count)))
    }

    public func path(standing count: Cardinal) -> Picture.Plane.Path {
        let count = Int(bitPattern: count)
        return count >= paths.count ? Picture.Plane.Path(text.path) : Picture.Plane.Path(subpaths: paths.prefix(count).flatMap(\.subpaths))
    }
}

extension Titling.Transcript.Row: Swift.Equatable {}
extension Titling.Transcript.Row: Swift.Hashable {}
