public import Ordinal

extension Transcript.Script {
    @frozen public struct Word: Hashable, Sendable {
        public var text: Swift.String
        public var paragraph: Ordinal
        public var line: Ordinal

        public init(_ text: Swift.String, paragraph: Ordinal, line: Ordinal) {
            self.text = text
            self.paragraph = paragraph
            self.line = line
        }
    }
}

extension Transcript.Script.Word {
    var key: Swift.String { Transcript.key(of: text) }
}
