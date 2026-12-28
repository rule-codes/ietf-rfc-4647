import Testing

@testable import IETF_RFC_4647

extension IETF.RFC.`4647` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

private enum Product: IETF.RFC.`4647`.Lookup.Supporting {
    static let languages: [IETF.BCP.`47`.Tag] = [.en, .nl]

    static let defaultLanguage: IETF.BCP.`47`.Tag = .en
}

extension IETF.RFC.`4647`.Test.Unit {
    @Test
    func `a supporting type takes the explicit language before the wanted ones, else its default`() throws {
        #expect(Product.language(explicit: .nl, wanted: try ranges("en")) == .nl)
        #expect(Product.language(wanted: try ranges("nl-BE")) == .nl)
        #expect(Product.language(wanted: try ranges("fr")) == .en)
        #expect(Product.language() == .en)
    }
}

private func tags(_ values: String...) throws -> [IETF.BCP.`47`.Tag] {
    try values.map { try IETF.BCP.`47`.Tag($0) }
}

private func failure(_ value: String) -> IETF.RFC.`4647`.Error? {
    do throws(IETF.RFC.`4647`.Error) {
        _ = try IETF.RFC.`4647`.Range(value)
        return nil
    } catch {
        return error
    }
}

private func range(_ value: String) throws(IETF.RFC.`4647`.Error) -> IETF.RFC.`4647`.Range {
    try IETF.RFC.`4647`.Range(value)
}

private func ranges(_ values: String...) throws(IETF.RFC.`4647`.Error) -> [IETF.RFC.`4647`.Range] {
    var result: [IETF.RFC.`4647`.Range] = []
    for value in values { result.append(try range(value)) }
    return result
}

private func values(_ tags: [IETF.BCP.`47`.Tag]) -> [String] { tags.map(\.value) }

extension IETF.RFC.`4647`.Test.Unit {
    @Test
    func `Basic filtering: de-de`() throws {
        let supported = try tags("de", "de-DE", "de-DE-1996", "de-Deva", "de-Latn-DE", "de-Latn-DE-1996", "en-DE")
        let result = IETF.RFC.`4647`.Filtering.basic(try ranges("de-de"), in: supported)
        #expect(values(result) == ["de-DE", "de-DE-1996"])
    }

    @Test
    func `Basic filtering: a prefix ends at a subtag boundary`() throws {
        let supported = try tags("de", "deu", "de-CH")
        #expect(values(IETF.RFC.`4647`.Filtering.basic(try ranges("de"), in: supported)) == ["de", "de-CH"])
    }

    @Test
    func `Basic filtering: star matches every tag`() throws {
        let supported = try tags("en", "nl-NL")
        #expect(values(IETF.RFC.`4647`.Filtering.basic(try ranges("*"), in: supported)) == ["en", "nl-NL"])
    }

    @Test
    func `Basic filtering: a star among other subtags matches no tag`() throws {
        let supported = try tags("de", "de-DE", "de-Latn-DE")
        #expect(values(IETF.RFC.`4647`.Filtering.basic(try ranges("de-*", "*-DE"), in: supported)) == [])
    }

    @Test
    func `Extended filtering: de-*-DE`() throws {
        let supported = try tags(
            "de-DE",
            "de-de",
            "de-Latn-DE",
            "de-Latn-DE-1996",
            "de-Deva-DE",
            "de",
            "de-x-DE",
            "de-Deva"
        )
        let result = IETF.RFC.`4647`.Filtering.extended(try ranges("de-*-DE"), in: supported)
        #expect(values(result) == ["de-DE", "de-Latn-DE", "de-Latn-DE-1996", "de-Deva-DE"])
    }

    @Test
    func `Extended filtering: a singleton ends the search`() throws {
        let supported = try tags("de-DE-x-private1", "de-x-private1-DE1")
        #expect(
            values(IETF.RFC.`4647`.Filtering.extended(try ranges("de-*-private1"), in: supported)) == []
        )
    }

    @Test
    func `Extended filtering: a leading star matches any language`() throws {
        let supported = try tags("en-US", "nl-US", "nl-NL")
        #expect(values(IETF.RFC.`4647`.Filtering.extended(try ranges("*-US"), in: supported)) == ["en-US", "nl-US"])
    }

    @Test
    func `Lookup: truncates one subtag at a time`() throws {
        let range = try range("zh-Hant-CN-x-private1-private2")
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
        let result = IETF.RFC.`4647`.Lookup.match(try ranges("fr-CA", "en-GB", "nl"), in: supported)
        #expect(result?.value == "en-GB")
    }

    @Test
    func `Lookup: no match gives none`() throws {
        let supported = try tags("nl")
        #expect(IETF.RFC.`4647`.Lookup.match(try ranges("fr-CA", "*"), in: supported) == nil)
    }

    @Test
    func `Lookup: case is ignored and the supported tag is returned`() throws {
        let supported = try tags("en-US")
        #expect(IETF.RFC.`4647`.Lookup.match(try ranges("EN-us-x-1"), in: supported)?.value == "en-US")
    }

    @Test
    func `Range: a tag gives the range of its subtags`() throws {
        let tag = try IETF.BCP.`47`.Tag("de-Latn-DE")
        let range = IETF.RFC.`4647`.Range(tag)
        #expect(range.subtags == ["de", "Latn", "DE"])
        #expect(String(describing: range) == "de-Latn-DE")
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
        #expect(IETF.RFC.`4647`.Filtering.basic(try ranges("en", "*"), in: supported).count == 1)
    }
}
