extension IETF.RFC.`4647` {
    public enum Error: Swift.Error, Equatable {
        case empty
        case invalidSubtag(String)
    }
}

extension IETF.RFC.`4647`.Error: Swift.Hashable {}
