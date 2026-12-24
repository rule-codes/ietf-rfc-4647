public import IETF_RFC_5646

extension IETF.RFC.`5646`.Registry {

    public func subtagsOutsidePrefixes(_ tag: IETF.RFC.`5646`.Tag) -> [String] {
        let subtags = tag.value.lowercased().split(separator: "-").map(String.init)
        var preceding = tag.language == nil ? 0 : 1
        var result: [String] = []
        func check(_ kind: Kind, _ subtag: String) {
            let prefixes = record(kind, subtag: subtag)?.prefixes ?? []
            let head = Array(subtags.prefix(preceding))
            let fits =
                prefixes.isEmpty
                || prefixes.contains { prefix in
                    IETF.RFC.`4647`.Filtering.matches(IETF.RFC.`4647`.Range(prefix), head)
                }
            if !fits { result.append(subtag) }
            preceding += 1
        }
        for extendedLanguage in tag.extendedLanguages {
            check(.extlang, extendedLanguage)
        }
        preceding += (tag.script == nil ? 0 : 1) + (tag.region == nil ? 0 : 1)
        for variant in tag.variants {
            check(.variant, variant)
        }
        return result
    }
}
