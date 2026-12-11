public import Picture

extension Titling.Passage {
    @frozen public struct Word: Sendable {
        public let text: Typesetting.Text
        public let x: Double
        public let baseline: Double
        public let row: Int
        public let bare: Double
    }
}
