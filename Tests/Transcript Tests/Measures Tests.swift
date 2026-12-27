import Testing
import Transcript

@Suite struct `Measures Tests` {
    @Test func `pace is words over the span`() throws {
        let transcript = `Alignment Tests`.spoken("een twee drie | vier vijf zes")
        #expect(transcript.span == .zero..<Rational(3))
        #expect(transcript.pace == (try Rate(2)))
    }

    @Test func `no words have no pace`() {
        #expect(Transcript([]).pace == nil)
        #expect(Transcript([]).span == nil)
    }

    @Test func `pauses are the gaps longer than the least asked for`() {
        let transcript = `Alignment Tests`.spoken("een twee | drie vier")
        let third = `Alignment Tests`.third
        let start = third * 2
        #expect(transcript.pauses(longerThan: .half) == [start..<(start + 1)])
        #expect(transcript.pauses(longerThan: Rational(1)).isEmpty)
    }

    @Test func `words that take no time have no pace`() {
        #expect(Transcript([.init("een", over: .half ..< .half)]).pace == nil)
    }

    @Test func `the span reaches from the earliest start to the latest end, in any order of the words`() {
        let transcript = Transcript([
            .init("twee", over: Rational(1)..<Rational(4)),
            .init("een", over: .zero..<Rational(2)),
        ])
        #expect(transcript.span == .zero..<Rational(4))
    }

    @Test func `words that overlap have no pause between them`() {
        let transcript = Transcript([
            .init("een", over: .zero..<Rational(2)),
            .init("twee", over: Rational(1)..<Rational(3)),
        ])
        #expect(transcript.pauses(longerThan: .zero).isEmpty)
    }
}
