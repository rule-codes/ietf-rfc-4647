public import IETF_BCP_47

extension IETF.RFC.`4647` {
    @frozen public struct Range: Sendable, Equatable, Hashable {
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

        public init(_ tag: IETF.BCP.`47`.Tag) {
            self.subtags = tag.value.split(separator: "-").map(String.init)
        }
    }
}

extension IETF.RFC.`4647`.Range {
    public var isWildcard: Bool { subtags.count == 1 && subtags[0] == "*" }

    public var value: String { subtags.joined(separator: "-") }
}

extension IETF.RFC.`4647`.Range: CustomStringConvertible {
    public var description: String { value }
}
