public import Interval
public import Rational

extension Transcript {
    @frozen public struct Word: Hashable {
        public var text: Swift.String
        public var span: Range<Rational>
        public var confidence: Interval.Unit<Double>?

        public init(_ text: Swift.String, over span: Range<Rational>, confidence: Interval.Unit<Double>? = nil) {
            self.text = text
            self.span = span
            self.confidence = confidence
        }
    }
}
