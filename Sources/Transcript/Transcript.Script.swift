public import Ordinal

extension Transcript {
    @frozen public struct Script: Hashable, Sendable {
        public var words: [Transcript.Script.Word]

        public init(_ text: Swift.String) {
            var words: [Transcript.Script.Word] = []
            var paragraph: UInt = 0
            var line: UInt = 0
            var blank = true
            var start = text.startIndex
            while true {
                let end = text[start...].firstIndex(of: "\n") ?? text.endIndex
                let row = text[start..<end]
                var spoken = false
                var index = row.startIndex
                while let first = row[index...].firstIndex(where: { !$0.isWhitespace }) {
                    let last = row[first...].firstIndex(where: \.isWhitespace) ?? row.endIndex
                    let token = row[first..<last]
                    if token.contains(where: { $0.isLetter || $0.isNumber }) {
                        words.append(Transcript.Script.Word(Swift.String(token), paragraph: Ordinal(paragraph), line: Ordinal(line)))
                        spoken = true
                    }
                    index = last
                }
                if spoken {
                    line += 1
                    blank = false
                } else if row.allSatisfy(\.isWhitespace), !blank {
                    paragraph += 1
                    line = 0
                    blank = true
                }
                guard end < text.endIndex else { break }
                start = text.index(after: end)
            }
            self.words = words
        }
    }
}

extension Transcript.Script {
    public var paragraphs: [Ordinal] {
        var paragraphs: [Ordinal] = []
        for word in words where paragraphs.last != word.paragraph {
            guard let index = paragraphs.firstIndex(where: { $0 >= word.paragraph }) else {
                paragraphs.append(word.paragraph)
                continue
            }
            if paragraphs[index] != word.paragraph { paragraphs.insert(word.paragraph, at: index) }
        }
        return paragraphs
    }
}
