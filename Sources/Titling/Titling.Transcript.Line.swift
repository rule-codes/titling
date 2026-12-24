public import Picture

extension Titling.Transcript {
    @frozen public struct Line: Hashable {
        public var mark: Mark
        public var text: Swift.String

        public init(_ mark: Mark, _ text: Swift.String) {
            self.mark = mark
            self.text = text
        }
    }
}

extension Titling.Transcript.Line {
    public init(typing text: Swift.String, prompt: Swift.String) {
        self.init(.prompt(prompt), text)
    }
}

extension Titling.Transcript.Line {
    public var length: Cardinal {
        Typesetting.Text.length(of: text)
    }

    var lead: Int {
        switch mark {
        case .prompt(let word), .label(let word, _): Int(bitPattern: Typesetting.Text.length(of: word)) + 1
        case .plain: 0
        }
    }

    func rows<Failure: Swift.Error>(within columns: Cardinal?, _ row: (Int, Swift.String) throws(Failure) -> Void) throws(Failure) {
        let room = columns.map { Swift.max(Int(clamping: $0) - lead, 1) }
        let bytes = text.utf8
        var paragraph = bytes.startIndex
        var offset = 0
        while true {
            var end = paragraph
            var count = 0
            while end < bytes.endIndex, bytes[end] != 0x0a {
                if bytes[end] & 0xc0 != 0x80 { count += 1 }
                bytes.formIndex(after: &end)
            }
            try Self.wrap(bytes[paragraph..<end], count: count, within: room) { start, words throws(Failure) in try row(offset + start, words) }
            guard end < bytes.endIndex else { return }
            offset += count
            paragraph = bytes.index(after: end)
        }
    }

    static func wrap<Failure: Swift.Error>(
        _ paragraph: Substring.UTF8View,
        count: Int,
        within room: Int?,
        _ row: (Int, Swift.String) throws(Failure) -> Void
    ) throws(Failure) {
        guard let room, count > room else { return try row(0, Swift.String(decoding: paragraph, as: UTF8.self)) }
        var first = paragraph.startIndex
        var firstAt = 0
        var last: Substring.Index?
        var index = paragraph.startIndex
        var at = 0
        while index < paragraph.endIndex {
            guard paragraph[index] != 0x20 else {
                paragraph.formIndex(after: &index)
                at += 1
                continue
            }
            let (word, wordAt) = (index, at)
            while index < paragraph.endIndex, paragraph[index] != 0x20 {
                if paragraph[index] & 0xc0 != 0x80 { at += 1 }
                paragraph.formIndex(after: &index)
            }
            if let end = last, at - firstAt > room {
                try row(firstAt, Swift.String(decoding: paragraph[first..<end], as: UTF8.self))
                (first, firstAt) = (word, wordAt)
            }
            last = index
        }
        try row(firstAt, Swift.String(decoding: paragraph[first...], as: UTF8.self))
    }
}
