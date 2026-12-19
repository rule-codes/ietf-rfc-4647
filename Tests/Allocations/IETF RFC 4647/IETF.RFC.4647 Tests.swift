#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_BCP_47
    import IETF_RFC_4647
    import Testing

    extension Allocations {
        static let tags: [IETF.BCP.`47`.Tag] = [
            try! IETF.BCP.`47`.Tag("en"), try! IETF.BCP.`47`.Tag("en-US"), try! IETF.BCP.`47`.Tag("de-CH"),
        ]
        static let ranges: [IETF.RFC.`4647`.Range] = [try! IETF.RFC.`4647`.Range("en-US")]

        @Test
        func `Range.init(_: some StringProtocol) keeps the subtags`() {
            // CEILING: the range keeps an array of subtag strings.
            Self.record("IETF.RFC.`4647`.Range.init(_: some StringProtocol)", expected: 6) {
                do { Benchmark.consume(try IETF.RFC.`4647`.Range("en-US")) } catch {}
            }
        }

        @Test
        func `Range.init(_: Tag) keeps the subtags of the tag`() {
            // CEILING: the range keeps an array of subtag strings.
            Self.record("IETF.RFC.`4647`.Range.init(_: IETF.BCP.`47`.Tag)", expected: 3) {
                Benchmark.consume(IETF.RFC.`4647`.Range(Self.tags[1]))
            }
        }

        @Test
        func `Filtering.basic(_:in:) keeps the matching tags`() {
            // CEILING: the match lowercases the subtags and keeps the results.
            Self.record("IETF.RFC.`4647`.Filtering.basic(_:in:)", expected: 13) {
                Benchmark.consume(IETF.RFC.`4647`.Filtering.basic(Self.ranges, in: Self.tags))
            }
        }

        @Test
        func `Filtering.extended(_:in:) keeps the matching tags`() {
            // CEILING: the match lowercases the subtags and keeps the results.
            Self.record("IETF.RFC.`4647`.Filtering.extended(_:in:)", expected: 13) {
                Benchmark.consume(IETF.RFC.`4647`.Filtering.extended(Self.ranges, in: Self.tags))
            }
        }

        @Test
        func `Lookup.match(_:in:) keeps the candidates`() {
            // CEILING: the match keeps a dictionary of candidates and shortened ranges.
            Self.record("IETF.RFC.`4647`.Lookup.match(_:in:)", expected: 3) {
                Benchmark.consume(IETF.RFC.`4647`.Lookup.match(Self.ranges, in: Self.tags))
            }
        }

        @Test
        func `Range.value joins the subtags`() {
            // CEILING: a short joined string stays inline.
            Self.record("IETF.RFC.`4647`.Range.value", expected: 0) { Benchmark.consume(Self.ranges[0].value) }
        }

        @Test
        func `Range.description joins the subtags`() {
            // CEILING: a short joined string stays inline.
            Self.record("IETF.RFC.`4647`.Range.description", expected: 0) { Benchmark.consume(Self.ranges[0].description) }
        }

        @Test
        func `Range.isWildcard compares the subtags`() {
            // CEILING: the comparison allocates nothing.
            Self.record("IETF.RFC.`4647`.Range.isWildcard", expected: 0) { Benchmark.consume(Self.ranges[0].isWildcard) }
        }
    }
#endif
