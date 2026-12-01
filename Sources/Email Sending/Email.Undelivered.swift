public import Email_Standard

extension Email {

    /// A letter that a sender did not hand on, and why.
    public struct Undelivered: Swift.Error, Hashable, Sendable {

        /// Why the letter was not handed on, in words for a person.
        public let reason: String

        public init(_ reason: some StringProtocol) {
            self.reason = String(reason)
        }
    }
}

extension Email.Undelivered: CustomStringConvertible {

    public var description: String { "Undelivered: \(reason)" }
}
