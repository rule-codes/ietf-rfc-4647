public import IETF_BCP_47

extension IETF.RFC.`4647`.Lookup {
    public protocol Supporting {
        static var languages: [IETF.BCP.`47`.Tag] { get }

        static var defaultLanguage: IETF.BCP.`47`.Tag { get }
    }
}

extension IETF.RFC.`4647`.Lookup.Supporting {
    public static func language(explicit: IETF.BCP.`47`.Tag? = nil, wanted: [IETF.RFC.`4647`.Range] = []) -> IETF.BCP.`47`.Tag {
        let ranges = (explicit.map { [IETF.RFC.`4647`.Range($0)] } ?? []) + wanted
        return IETF.RFC.`4647`.Lookup.match(ranges, in: languages) ?? defaultLanguage
    }
}
