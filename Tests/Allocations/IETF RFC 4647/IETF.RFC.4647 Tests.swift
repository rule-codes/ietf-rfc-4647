#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_BCP_47
    import IETF_RFC_4647
    import IETF_RFC_5646
    import Testing

    extension Allocations {
        static func tags() throws -> [IETF.BCP.`47`.Tag] {
            [try IETF.BCP.`47`.Tag("en"), try IETF.BCP.`47`.Tag("en-US"), try IETF.BCP.`47`.Tag("de-CH")]
        }

        static func ranges() throws -> [IETF.RFC.`4647`.Range] { [try IETF.RFC.`4647`.Range("en-US")] }

        @Test
        func `Range.init(_: some StringProtocol) keeps the subtags`() {
            // CEILING: the range keeps an array of subtag strings.
            Self.record("IETF.RFC.`4647`.Range.init(_: some StringProtocol)", expected: 6) {
                do { Benchmark.consume(try IETF.RFC.`4647`.Range("en-US")) } catch {}
            }
        }

        @Test
        func `Range.init(_: Tag) keeps the subtags of the tag`() throws {
            let tags = try Self.tags()
            // CEILING: the range keeps an array of subtag strings.
            Self.record("IETF.RFC.`4647`.Range.init(_: IETF.BCP.`47`.Tag)", expected: 3) {
                Benchmark.consume(IETF.RFC.`4647`.Range(tags[1]))
            }
        }

        @Test
        func `Filtering.basic(_:in:) keeps the matching tags`() throws {
            let tags = try Self.tags()
            let ranges = try Self.ranges()
            // CEILING: the match lowercases the subtags and keeps the results.
            Self.record("IETF.RFC.`4647`.Filtering.basic(_:in:)", expected: 13) {
                Benchmark.consume(IETF.RFC.`4647`.Filtering.basic(ranges, in: tags))
            }
        }

        @Test
        func `Filtering.extended(_:in:) keeps the matching tags`() throws {
            let tags = try Self.tags()
            let ranges = try Self.ranges()
            // CEILING: the match lowercases the subtags and keeps the results.
            Self.record("IETF.RFC.`4647`.Filtering.extended(_:in:)", expected: 13) {
                Benchmark.consume(IETF.RFC.`4647`.Filtering.extended(ranges, in: tags))
            }
        }

        @Test
        func `Lookup.match(_:in:) keeps the candidates`() throws {
            let tags = try Self.tags()
            let ranges = try Self.ranges()
            // CEILING: the match keeps a dictionary of candidates and shortened ranges.
            Self.record("IETF.RFC.`4647`.Lookup.match(_:in:)", expected: 3) {
                Benchmark.consume(IETF.RFC.`4647`.Lookup.match(ranges, in: tags))
            }
        }

        @Test
        func `Range.value joins the subtags`() throws {
            let ranges = try Self.ranges()
            // CEILING: a short joined string stays inline.
            Self.record("IETF.RFC.`4647`.Range.value", expected: 0) { Benchmark.consume(ranges[0].value) }
        }

        @Test
        func `Range.description joins the subtags`() throws {
            let ranges = try Self.ranges()
            // CEILING: a short joined string stays inline.
            Self.record("IETF.RFC.`4647`.Range.description", expected: 0) { Benchmark.consume(ranges[0].description) }
        }

        @Test
        func `Range.isWildcard compares the subtags`() throws {
            let ranges = try Self.ranges()
            // CEILING: the comparison allocates nothing.
            Self.record("IETF.RFC.`4647`.Range.isWildcard", expected: 0) { Benchmark.consume(ranges[0].isWildcard) }
        }

        static func registry() throws -> IETF.RFC.`5646`.Registry {
            try IETF.RFC.`5646`.Registry(
                """
                File-Date: 2009-09-01
                %%
                Type: variant
                Subtag: 1994
                Description: Standardized Resian orthography
                Added: 2009-09-01
                Prefix: sl-rozaj
                """
            )
        }

        @Test
        func `subtagsOutsidePrefixes(_:) keeps the subtags that fit no prefix`() throws {
            let registry = try Self.registry()
            let tag = try IETF.RFC.`5646`.Tag("is-1994")
            // CEILING: the check splits the tag, parses each prefix and keeps the subtags that fit none.
            Self.record("IETF.RFC.`5646`.Registry.subtagsOutsidePrefixes(_:)", expected: 9) {
                Benchmark.consume(registry.subtagsOutsidePrefixes(tag))
            }
        }
    }
#endif
