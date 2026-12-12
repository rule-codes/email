public import Email

extension Email {

    public struct Undelivered: Swift.Error, Hashable, Sendable {

        public let reason: String

        public init(_ reason: some StringProtocol) {
            self.reason = String(reason)
        }
    }
}

extension Email.Undelivered: CustomStringConvertible {

    public var description: String { "Undelivered: \(reason)" }
}
