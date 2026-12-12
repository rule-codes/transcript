#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Transcript

    extension Allocations {
        @Test
        func `Transcript.Script.init(_:) keeps one array of words`() {
            Self.record("Transcript.Script.init(_:)", expected: 1) { Benchmark.consume(Transcript.Script("a")) }
        }
    }
#endif
