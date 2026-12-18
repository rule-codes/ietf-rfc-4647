public import IETF_BCP_47

extension IETF.RFC.`4647` {
    /// A language range: `*`, or subtags joined by `-`, where `*` may stand for a subtag.
    @frozen public struct Range: Sendable, Equatable, Hashable {
        /// The subtags of the range as written, in order.
        public let subtags: [String]

        public init(_ value: some StringProtocol) throws(Error) {
            guard !value.isEmpty else { throw .empty }
            var subtags: [String] = []
            for (index, part) in value.split(separator: "-", omittingEmptySubsequences: false).enumerated() {
                let subtag = String(part)
                if subtag == "*" {
                    subtags.append(subtag)
                    continue
                }
                guard (1...8).contains(subtag.utf8.count) else { throw .invalidSubtag(subtag) }
                for byte in subtag.utf8 {
                    let isLetter = (65...90).contains(byte) || (97...122).contains(byte)
                    let isDigit = (48...57).contains(byte)
                    guard isLetter || (isDigit && index > 0) else { throw .invalidSubtag(subtag) }
                }
                subtags.append(subtag)
            }
            self.subtags = subtags
        }

        /// A range that matches the tag itself and every tag it is a prefix of.
        public init(_ tag: IETF.BCP.`47`.Tag) {
            self.subtags = tag.value.split(separator: "-").map(String.init)
        }

        /// True for the range `*`, which matches every tag.
        public var isWildcard: Bool { subtags == ["*"] }

        public var value: String { subtags.joined(separator: "-") }
    }
}

extension IETF.RFC.`4647`.Range: CustomStringConvertible {
    public var description: String { value }
}

extension IETF.RFC.`4647`.Range: ExpressibleByStringLiteral {
    /// A literal that is not a valid range stops the program.
    public init(stringLiteral value: String) {
        do { try self.init(value) } catch { fatalError("Invalid language range: \(value)") }
    }
}
