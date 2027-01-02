public import IETF_RFC_4647

extension IETF.RFC.`4647` {

    public enum Laws {}
}

extension IETF.RFC.`4647`.Laws {

    public static func supporting<Supporting: IETF.RFC.`4647`.Lookup.Supporting>(
        _: Supporting.Type
    ) -> Bool {
        let supported = Supporting.languages.map { $0.value.lowercased() }
        let fallback = Supporting.defaultLanguage.value.lowercased()
        return supported.contains(fallback)
            && Supporting.language().value.lowercased() == fallback
            && Supporting.languages.allSatisfy { tag in
                Supporting.language(explicit: tag).value.lowercased() == tag.value.lowercased()
            }
    }
}
