public import IETF_BCP_47

extension IETF.RFC.`4647` {
    /// Filtering (RFC 4647 section 3.3): every tag that a range matches.
    public enum Filtering {
        /// Basic filtering: a tag matches a range that equals it or is a prefix of it
        /// ending at a subtag boundary. The range `*` matches every tag. A range with
        /// a `*` among its subtags matches nothing. Case is ignored.
        /// The tags come back in the order of `supported`, each once.
        public static func basic(
            _ ranges: [Range],
            in supported: [IETF.BCP.`47`.Tag]
        ) -> [IETF.BCP.`47`.Tag] {
            filter(supported) { tag in
                ranges.contains { range in
                    if range.isWildcard { return true }
                    if range.subtags.contains("*") { return false }
                    let range = range.subtags.map { $0.lowercased() }
                    let tag = subtags(of: tag)
                    return tag.count >= range.count && Array(tag.prefix(range.count)) == range
                }
            }
        }

        /// Extended filtering: `*` in a range stands for any run of subtags. After the
        /// first subtag, a single-character subtag of the tag (an extension or private-use
        /// singleton) ends the search for a match. Case is ignored.
        /// The tags come back in the order of `supported`, each once.
        public static func extended(
            _ ranges: [Range],
            in supported: [IETF.BCP.`47`.Tag]
        ) -> [IETF.BCP.`47`.Tag] {
            filter(supported) { tag in
                ranges.contains { matches($0, tag) }
            }
        }

        private static func matches(_ range: Range, _ tag: IETF.BCP.`47`.Tag) -> Bool {
            let range = range.subtags.map { $0.lowercased() }
            let tag = subtags(of: tag)
            guard let first = range.first, let tagFirst = tag.first else { return false }
            guard first == "*" || first == tagFirst else { return false }
            var r = 1
            var t = 1
            while r < range.count {
                if range[r] == "*" {
                    r += 1
                } else if t >= tag.count {
                    return false
                } else if tag[t] == range[r] {
                    r += 1
                    t += 1
                } else if tag[t].utf8.count == 1 {
                    return false
                } else {
                    t += 1
                }
            }
            return true
        }

        private static func subtags(of tag: IETF.BCP.`47`.Tag) -> [String] {
            tag.value.lowercased().split(separator: "-").map(String.init)
        }

        private static func filter(
            _ supported: [IETF.BCP.`47`.Tag],
            _ isIncluded: (IETF.BCP.`47`.Tag) -> Bool
        ) -> [IETF.BCP.`47`.Tag] {
            var seen: Set<IETF.BCP.`47`.Tag> = []
            return supported.filter { isIncluded($0) && seen.insert($0).inserted }
        }
    }
}
