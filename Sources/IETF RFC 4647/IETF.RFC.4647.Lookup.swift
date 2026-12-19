public import IETF_BCP_47

extension IETF.RFC.`4647` {
    public enum Lookup {}
}

extension IETF.RFC.`4647`.Lookup {
    public static func match(
        _ ranges: [IETF.RFC.`4647`.Range],
        in supported: [IETF.BCP.`47`.Tag]
    ) -> IETF.BCP.`47`.Tag? {
        var candidates: [String: IETF.BCP.`47`.Tag] = [:]
        for tag in supported where candidates[tag.value.lowercased()] == nil {
            candidates[tag.value.lowercased()] = tag
        }
        for range in ranges where !range.isWildcard {
            var subtags = range.subtags.map { $0.lowercased() }
            while !subtags.isEmpty {
                if let hit = candidates[subtags.joined(separator: "-")] { return hit }
                subtags.removeLast()
                if let last = subtags.last, last.utf8.count == 1 { subtags.removeLast() }
            }
        }
        return nil
    }
}
