extension IETF.RFC.`4647` {
    public enum Error: Swift.Error, Sendable, Equatable {
        case empty
        case invalidSubtag(String)
    }
}
