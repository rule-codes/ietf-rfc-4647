public import IETF_RFC_5646

extension IETF.RFC.`5646`.Registry {

    public func subtagsOutsidePrefixes(_ tag: IETF.RFC.`5646`.Tag) -> [String] {
        var following = tag.value.lowercased().split(separator: "-").makeIterator()
        var preceding: [String] = []
        var result: [String] = []
        func pass() {
            if let subtag = following.next() { preceding.append(String(subtag)) }
        }
        func check(_ kind: Kind, _ subtag: String) {
            let prefixes = record(kind, subtag: subtag)?.prefixes ?? []
            let fits =
                prefixes.isEmpty
                || prefixes.contains { prefix in
                    IETF.RFC.`4647`.Filtering.matches(IETF.RFC.`4647`.Range(prefix), preceding)
                }
            if !fits { result.append(subtag) }
            pass()
        }
        pass()
        for extendedLanguage in tag.extendedLanguages {
            check(.extlang, extendedLanguage)
        }
        if tag.script != nil { pass() }
        if tag.region != nil { pass() }
        for variant in tag.variants {
            check(.variant, variant)
        }
        return result
    }
}
