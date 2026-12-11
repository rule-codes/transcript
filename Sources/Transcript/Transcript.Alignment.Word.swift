extension Transcript.Alignment {
    @frozen public struct Word: Hashable, Sendable {
        public var script: Transcript.Script.Word
        public var heard: Transcript.Alignment.Heard?
        var spoken: [Int]

        init(_ script: Transcript.Script.Word, heard: Transcript.Alignment.Heard?, spoken: [Int]) {
            self.script = script
            self.heard = heard
            self.spoken = spoken
        }
    }
}
