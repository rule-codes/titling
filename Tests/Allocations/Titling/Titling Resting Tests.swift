#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Titling

    extension Allocations {
        @Test
        func `A resting moment keeps one array of its parts`() {
            Self.record("Titling.Headline.Moment.resting(_:)", expected: 1) { Benchmark.consume(Titling.Headline.Moment.resting(3)) }
            Self.record("Titling.Marquee.Moment.resting(_:)", expected: 1) { Benchmark.consume(Titling.Marquee.Moment.resting(3)) }
            Self.record("Titling.Passage.Moment.resting(_:)", expected: 1) { Benchmark.consume(Titling.Passage.Moment.resting(3)) }
            Self.record("Titling.Subtitle.Moment.resting(_:)", expected: 1) { Benchmark.consume(Titling.Subtitle.Moment.resting(3)) }
            Self.record("Titling.Title.Moment.resting(_:)", expected: 1) { Benchmark.consume(Titling.Title.Moment.resting(3)) }
            Self.record("Titling.Transcript.Moment.resting(_:)", expected: 1) { Benchmark.consume(Titling.Transcript.Moment.resting(3)) }
        }
    }
#endif
