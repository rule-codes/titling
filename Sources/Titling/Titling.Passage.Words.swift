extension Titling.Passage {
    struct Words {
        var rest: Substring
        let lines: Bool

        init(_ text: Substring, lines: Bool) {
            self.rest = text
            self.lines = lines
        }
    }
}

extension Titling.Passage.Words: IteratorProtocol {
    mutating func next() -> Substring? {
        while let first = rest.first, separates(first) { rest = rest.dropFirst() }
        guard !rest.isEmpty else { return nil }
        let end = rest.firstIndex(where: separates) ?? rest.endIndex
        let word = rest[..<end]
        rest = rest[end...]
        return word
    }

    func separates(_ character: Character) -> Bool {
        character == " " || (lines && character == "\n")
    }
}
