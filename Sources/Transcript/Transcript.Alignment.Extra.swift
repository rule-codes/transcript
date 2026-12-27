public import Ordinal

extension Transcript.Alignment {
    @frozen public struct Extra: Hashable {
        public var word: Transcript.Word
        public var after: Ordinal?
        var paragraph: Ordinal?
        var spoken: Int

        init(_ word: Transcript.Word, after: Ordinal?, paragraph: Ordinal?, spoken: Int) {
            self.word = word
            self.after = after
            self.paragraph = paragraph
            self.spoken = spoken
        }
    }
}
