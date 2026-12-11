public import Ordinal

extension Transcript.Alignment {
    @frozen public struct Extra: Hashable, Sendable {
        public var word: Transcript.Word
        public var after: Ordinal?
        var spoken: Int

        init(_ word: Transcript.Word, after: Ordinal?, spoken: Int) {
            self.word = word
            self.after = after
            self.spoken = spoken
        }
    }
}
