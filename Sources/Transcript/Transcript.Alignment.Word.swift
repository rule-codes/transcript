extension Transcript.Alignment {
    @frozen public struct Word: Hashable {
        public var script: Transcript.Script.Word
        public var heard: Transcript.Alignment.Heard?
        var spoken: Range<Int>

        init(_ script: Transcript.Script.Word, heard: Transcript.Alignment.Heard?, spoken: Range<Int>) {
            self.script = script
            self.heard = heard
            self.spoken = spoken
        }
    }
}
