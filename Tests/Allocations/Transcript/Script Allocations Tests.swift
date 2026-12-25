#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Transcript

    extension Allocations {
        @Test
        func `Transcript.Script.init(_:) keeps one array of words`() {
            Self.record("Transcript.Script.init(_:)", expected: 1) { Benchmark.consume(Transcript.Script("a")) }
        }

        @Test
        func `Transcript.Script.paragraphs keeps one array for words in order`() {
            let script = Transcript.Script("a\n\nb\n\nc\n\nd\n\ne")
            Self.record("Transcript.Script.paragraphs", expected: 1) { Benchmark.consume(script.paragraphs) }
        }
    }
#endif
