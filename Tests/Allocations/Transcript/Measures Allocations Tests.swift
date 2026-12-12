#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Rational
    import Testing
    import Transcript

    extension Allocations {
        static let spoken = Transcript([
            Transcript.Word("een", over: Rational(0)..<Rational(1)),
            Transcript.Word("twee", over: Rational(1)..<Rational(3)),
        ])

        @Test
        func `Transcript.span compares the bounds as Rational values`() {
            Self.record("Transcript.span", expected: 4) { Benchmark.consume(Self.spoken.span) }
        }

        @Test
        func `Transcript.pace divides Rational values`() {
            Self.record("Transcript.pace", expected: 31) { Benchmark.consume(Self.spoken.pace) }
        }
    }
#endif
