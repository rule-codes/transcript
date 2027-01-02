public import Ordinal

extension Transcript {
    @frozen public struct Script: Hashable {
        public var words: [Transcript.Script.Word]

        public init(_ text: Swift.String) {
            var words: [Transcript.Script.Word] = []
            var paragraph: UInt = 0
            var rest = text[...]
            while !rest.isEmpty {
                var line: UInt = 0
                var ended = false
                while !ended, !rest.isEmpty {
                    var row = Transcript.Script.take(from: &rest) { $0 != "\n" }
                    rest = rest.dropFirst()
                    var blank = true
                    var spoken = false
                    while !row.isEmpty {
                        row = row.drop(while: { $0.isWhitespace })
                        let token = Transcript.Script.take(from: &row) { !$0.isWhitespace }
                        if !token.isEmpty { blank = false }
                        if token.contains(where: { $0.isLetter || $0.isNumber }) {
                            words.append(Transcript.Script.Word(Swift.String(token), paragraph: Ordinal(paragraph), line: Ordinal(line)))
                            spoken = true
                        }
                    }
                    if spoken { line += 1 }
                    ended = blank && line > 0
                }
                paragraph += 1
            }
            self.words = words
        }
    }
}

extension Transcript.Script {
    static func take(from rest: inout Substring, while belongs: (Character) -> Bool) -> Substring {
        let whole = rest
        let end = whole.firstIndex { !belongs($0) } ?? whole.endIndex
        rest = whole[end...]
        return whole[..<end]
    }
}

extension Transcript.Script {
    public var paragraphs: [Ordinal] {
        var paragraphs: [Ordinal] = []
        paragraphs.reserveCapacity(words.count)
        var ascending = true
        for word in words where paragraphs.last != word.paragraph {
            if let last = paragraphs.last, word.paragraph < last { ascending = false }
            paragraphs.append(word.paragraph)
        }
        return ascending ? paragraphs : Set(paragraphs).sorted()
    }
}
