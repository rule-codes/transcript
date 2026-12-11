public import Ordinal

extension Transcript {
    @frozen public struct Script: Hashable, Sendable {
        public var words: [Transcript.Script.Word]

        public init(_ text: Swift.String) {
            var words: [Transcript.Script.Word] = []
            var paragraph: UInt = 0
            var line: UInt = 0
            var blank = true
            for row in text.split(separator: "\n", omittingEmptySubsequences: false) {
                let tokens = row.split(whereSeparator: \.isWhitespace)
                    .map { Transcript.Script.Word(Swift.String($0), paragraph: Ordinal(paragraph), line: Ordinal(line)) }
                    .filter { !$0.key.isEmpty }
                if tokens.isEmpty {
                    if row.allSatisfy(\.isWhitespace), !blank {
                        paragraph += 1
                        line = 0
                        blank = true
                    }
                    continue
                }
                words += tokens
                line += 1
                blank = false
            }
            self.words = words
        }
    }
}

extension Transcript.Script {
    public var paragraphs: [Ordinal] {
        Swift.Set(words.map(\.paragraph)).sorted()
    }
}
