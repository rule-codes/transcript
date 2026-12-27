#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Rational
    import Testing
    import Transcript

    extension Allocations {
        @Test
        func `Transcript.Alignment.init(_:to:) builds the path table and the aligned words`() {
            let script = Transcript.Script("een twee")
            let spoken = Transcript([
                Transcript.Word("een", over: Rational(0)..<Rational(1)),
                Transcript.Word("twee", over: Rational(1)..<Rational(3)),
            ])
            Self.record("Transcript.Alignment.init(_:to:)", expected: 163) { Benchmark.consume(Transcript.Alignment(script, to: spoken)) }
        }

        @Test
        func `Transcript.Alignment.transcript(ofParagraph:) gathers the words of one paragraph`() {
            let spoken = Transcript([
                Transcript.Word("een", over: Rational(0)..<Rational(1)),
                Transcript.Word("eh", over: Rational(1)..<Rational(2)),
                Transcript.Word("twee", over: Rational(2)..<Rational(3)),
            ])
            let alignment = Transcript.Alignment(Transcript.Script("een twee"), to: spoken)
            Self.record("Transcript.Alignment.transcript(ofParagraph:)", expected: 3) { Benchmark.consume(alignment.transcript(ofParagraph: 0)) }
        }
    }
#endif
