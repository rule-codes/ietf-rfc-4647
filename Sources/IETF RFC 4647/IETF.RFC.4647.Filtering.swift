public import IETF_BCP_47

extension IETF.RFC.`4647` {
    public enum Filtering {}
}

extension IETF.RFC.`4647`.Filtering {
    public static func basic(
        _ ranges: [IETF.RFC.`4647`.Range],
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

    public static func extended(
        _ ranges: [IETF.RFC.`4647`.Range],
        in supported: [IETF.BCP.`47`.Tag]
    ) -> [IETF.BCP.`47`.Tag] {
        filter(supported) { tag in
            let subtags = subtags(of: tag)
            return ranges.contains { matches($0, subtags) }
        }
    }

    static func matches(_ range: IETF.RFC.`4647`.Range, _ tag: [String]) -> Bool {
        let range = range.subtags.map { $0.lowercased() }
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
