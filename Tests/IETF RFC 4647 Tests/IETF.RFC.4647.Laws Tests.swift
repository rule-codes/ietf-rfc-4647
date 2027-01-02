import IETF_RFC_4647
import IETF_RFC_4647_Test_Support
import Testing

@Suite struct `IETF.RFC.4647.Laws Tests` {
    enum Product: IETF.RFC.`4647`.Lookup.Supporting {
        static let languages: [IETF.BCP.`47`.Tag] = [.en, .nl]

        static let defaultLanguage: IETF.BCP.`47`.Tag = .en
    }

    enum Unsupported: IETF.RFC.`4647`.Lookup.Supporting {
        static let languages: [IETF.BCP.`47`.Tag] = [.nl]

        static let defaultLanguage: IETF.BCP.`47`.Tag = .en
    }

    @Test
    func `a supporting type supports its default and every language it lists`() {
        #expect(IETF.RFC.`4647`.Laws.supporting(Product.self))
    }

    @Test
    func `a default that is not supported breaks the law`() {
        #expect(!IETF.RFC.`4647`.Laws.supporting(Unsupported.self))
    }
}
