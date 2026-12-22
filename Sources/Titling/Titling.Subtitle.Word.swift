public import Picture

extension Titling.Subtitle {
    @frozen public struct Word {
        public let text: Typesetting.Text
        public let x: Double
        public let baseline: Double
        public let size: Double
        public let line: Int
        public let index: Int
    }
}

extension Titling.Subtitle.Word: Swift.Equatable {}
extension Titling.Subtitle.Word: Swift.Hashable {}
