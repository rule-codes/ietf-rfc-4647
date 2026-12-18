public import IETF_BCP_47

extension IETF.RFC.`4647` {
    /// Lookup (RFC 4647 section 3.4): the one best tag, or none.
    public enum Lookup {
        /// Gives the first supported tag that a wanted range matches by truncation.
        ///
        /// Ranges are tried in the order given. Each is shortened from the right, one subtag
        /// at a time, and a single-character subtag left at the end is dropped with it.
        /// A range `*` is ignored. Tags compare without regard to case. Gives `nil` when
        /// nothing matches; the caller then uses its default.
        public static func match(
            _ ranges: [Range],
            in supported: [IETF.BCP.`47`.Tag]
        ) -> IETF.BCP.`47`.Tag? {
            let candidates = supported.map { ($0, $0.value.lowercased()) }
            for range in ranges where !range.isWildcard {
                var subtags = range.subtags.map { $0.lowercased() }
                while !subtags.isEmpty {
                    let joined = subtags.joined(separator: "-")
                    if let hit = candidates.first(where: { $0.1 == joined }) { return hit.0 }
                    subtags.removeLast()
                    if let last = subtags.last, last.utf8.count == 1 { subtags.removeLast() }
                }
            }
            return nil
        }
    }
}
