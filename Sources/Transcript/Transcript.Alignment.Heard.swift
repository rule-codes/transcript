public import Rational

extension Transcript.Alignment {
    @frozen public struct Heard: Hashable, Sendable {
        public var words: [Transcript.Word]
        public var span: Range<Rational>
        public var exact: Bool
    }
}
