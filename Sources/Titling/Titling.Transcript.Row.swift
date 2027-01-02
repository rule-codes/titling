public import Picture

extension Titling.Transcript {
    @frozen public struct Row {
        public let start: Int
        public let text: Typesetting.Text
        public let paths: [Picture.Plane.Path]

        public init(start: Cardinal, text: Typesetting.Text) {
            self.start = Int(clamping: start)
            self.text = text
            self.paths = text.glyphs.map { Picture.Plane.Path($0.path) }
        }
    }
}

extension Titling.Transcript.Row {
    public func standing(_ count: Cardinal) -> Cardinal {
        let (past, before) = UInt(count).subtractingReportingOverflow(UInt(clamping: start))
        return before ? .zero : Cardinal(Swift.min(past, UInt(paths.count)))
    }

    public func path(standing count: Cardinal) -> Picture.Plane.Path {
        let count = UInt(count)
        return count >= UInt(paths.count) ? Picture.Plane.Path(text.path) : Picture.Plane.Path(subpaths: zip(0..<count, paths).flatMap({ $0.1.subpaths }))
    }
}

extension Titling.Transcript.Row: Swift.Equatable {}
extension Titling.Transcript.Row: Swift.Hashable {}
