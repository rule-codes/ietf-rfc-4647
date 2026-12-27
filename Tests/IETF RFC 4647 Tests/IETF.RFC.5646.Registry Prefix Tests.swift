import IETF_RFC_4647
import IETF_RFC_5646
import Testing

private let text = """
    File-Date: 2009-09-01
    %%
    Type: extlang
    Subtag: cmn
    Description: Mandarin Chinese
    Added: 2009-09-01
    Preferred-Value: cmn
    Prefix: zh
    %%
    Type: variant
    Subtag: rozaj
    Description: Resian
    Added: 2009-09-01
    Prefix: sl
    %%
    Type: variant
    Subtag: biske
    Description: The San Giorgio dialect of Resian
    Added: 2009-09-01
    Prefix: sl-rozaj
    %%
    Type: variant
    Subtag: 1994
    Description: Standardized Resian orthography
    Added: 2009-09-01
    Prefix: sl-rozaj
    Prefix: sl-rozaj-biske
    %%
    Type: variant
    Subtag: fonipa
    Description: International Phonetic Alphabet
    Added: 2009-09-01
    """

@Suite
struct `IETF.RFC.5646.Registry Prefix Tests` {

    @Test(arguments: [
        ("sl-IT-rozaj", [String]()),
        ("sl-IT-rozaj-biske-1994", []),
        ("sl-Latn-IT-rozaj-biske-1994", []),
        ("zh-cmn-Hans-CN", []),
        ("en-fonipa", []),
        ("is-1994", ["1994"]),
        ("sl-biske-rozaj", ["biske"]),
        ("en-cmn", ["cmn"]),
        ("sl-nedis", []),
    ])
    func `a variant or extended language fits one of its prefixes`(value: String, outside: [String]) throws {
        let registry = try IETF.RFC.`5646`.Registry(text)
        #expect(registry.subtagsOutsidePrefixes(try IETF.RFC.`5646`.Tag(value)) == outside)
    }
}
