extension Email.Attachment {

    public struct Filename: Sendable, Hashable, RawRepresentable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension Email.Attachment.Filename {
    public init(_ text: some StringProtocol) {
        self.init(rawValue: String(text))
    }
}

extension Email.Attachment.Filename: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self.init(rawValue: value)
    }
}

extension Email.Attachment.Filename: CustomStringConvertible {
    public var description: String { rawValue }
}
