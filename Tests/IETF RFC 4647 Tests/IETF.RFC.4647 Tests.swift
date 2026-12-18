import Testing

@testable import IETF_RFC_4647

extension IETF.RFC.`4647` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

private func tags(_ values: String...) throws -> [IETF.BCP.`47`.Tag] {
    try values.map { try IETF.BCP.`47`.Tag($0) }
}

private func failure(_ value: String) -> IETF.RFC.`4647`.Error? {
    do {
        _ = try IETF.RFC.`4647`.Range(value)
        return nil
    } catch {
        return error
    }
}

private func range(_ value: String) throws -> IETF.RFC.`4647`.Range {
    do { return try IETF.RFC.`4647`.Range(value) } catch { throw error }
}

private func values(_ tags: [IETF.BCP.`47`.Tag]) -> [String] { tags.map(\.value) }

extension IETF.RFC.`4647`.Test.Unit {
    // RFC 4647 section 3.3.1: the range "de-de".
    @Test
    func `Basic filtering: de-de`() throws {
        let supported = try tags("de", "de-DE", "de-DE-1996", "de-Deva", "de-Latn-DE", "de-Latn-DE-1996", "en-DE")
        let result = IETF.RFC.`4647`.Filtering.basic(["de-de"], in: supported)
        #expect(values(result) == ["de-DE", "de-DE-1996"])
    }

    @Test
    func `Basic filtering: a prefix ends at a subtag boundary`() throws {
        let supported = try tags("de", "deu", "de-CH")
        #expect(values(IETF.RFC.`4647`.Filtering.basic(["de"], in: supported)) == ["de", "de-CH"])
    }

    @Test
    func `Basic filtering: star matches every tag`() throws {
        let supported = try tags("en", "nl-NL")
        #expect(values(IETF.RFC.`4647`.Filtering.basic(["*"], in: supported)) == ["en", "nl-NL"])
    }

    // RFC 4647 section 3.3.2: the range "de-*-DE".
    @Test
    func `Extended filtering: de-*-DE`() throws {
        let supported = try tags(
            "de-DE", "de-de", "de-Latn-DE", "de-Latn-DE-1996", "de-Deva-DE", "de", "de-x-DE", "de-Deva"
        )
        let result = IETF.RFC.`4647`.Filtering.extended(["de-*-DE"], in: supported)
        #expect(values(result) == ["de-DE", "de-Latn-DE", "de-Latn-DE-1996", "de-Deva-DE"])
    }

    @Test
    func `Extended filtering: a singleton ends the search`() throws {
        let supported = try tags("de-DE-x-private1", "de-x-private1-DE1")
        #expect(
            values(IETF.RFC.`4647`.Filtering.extended(["de-*-private1"], in: supported)) == []
        )
    }

    @Test
    func `Extended filtering: a leading star matches any language`() throws {
        let supported = try tags("en-US", "nl-US", "nl-NL")
        #expect(values(IETF.RFC.`4647`.Filtering.extended(["*-US"], in: supported)) == ["en-US", "nl-US"])
    }

    // RFC 4647 section 3.4: truncation of "zh-Hant-CN-x-private1-private2".
    @Test
    func `Lookup: truncates one subtag at a time`() throws {
        let range: IETF.RFC.`4647`.Range = "zh-Hant-CN-x-private1-private2"
        for (supported, expected) in [
            (["zh-Hant-CN", "zh-Hant", "zh"], "zh-Hant-CN"),
            (["zh-Hant", "zh"], "zh-Hant"),
            (["zh"], "zh"),
        ] {
            let result = IETF.RFC.`4647`.Lookup.match([range], in: try supported.map { try IETF.BCP.`47`.Tag($0) })
            #expect(result?.value == expected)
        }
    }

    @Test
    func `Lookup: ranges are tried in order`() throws {
        let supported = try tags("nl", "en-GB")
        let result = IETF.RFC.`4647`.Lookup.match(["fr-CA", "en-GB", "nl"], in: supported)
        #expect(result?.value == "en-GB")
    }

    @Test
    func `Lookup: no match gives none`() throws {
        let supported = try tags("nl")
        #expect(IETF.RFC.`4647`.Lookup.match(["fr-CA", "*"], in: supported) == nil)
    }

    @Test
    func `Lookup: case is ignored and the supported tag is returned`() throws {
        let supported = try tags("en-US")
        #expect(IETF.RFC.`4647`.Lookup.match(["EN-us-x-1"], in: supported)?.value == "en-US")
    }
}

extension IETF.RFC.`4647`.Test.`Edge Case` {
    @Test
    func `Range: valid forms`() throws {
        let star = try range("*")
        #expect(star.isWildcard)
        let extended = try range("de-*-DE")
        #expect(extended.subtags == ["de", "*", "DE"])
        let year = try range("en-1996")
        #expect(year.value == "en-1996")
    }

    @Test
    func `Range: invalid forms are refused`() {
        #expect(failure("") == IETF.RFC.`4647`.Error.empty)
        #expect(failure("en-") == IETF.RFC.`4647`.Error.invalidSubtag(""))
        #expect(failure("en-123456789") == IETF.RFC.`4647`.Error.invalidSubtag("123456789"))
        #expect(failure("1en") == IETF.RFC.`4647`.Error.invalidSubtag("1en"))
        #expect(failure("e_n") == IETF.RFC.`4647`.Error.invalidSubtag("e_n"))
    }

    @Test
    func `Filtering gives each tag once`() throws {
        let supported = try tags("en", "en")
        #expect(IETF.RFC.`4647`.Filtering.basic(["en", "*"], in: supported).count == 1)
    }
}
