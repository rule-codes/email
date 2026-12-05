public import IETF_RFC_2046

extension Email {

    public enum Error: Swift::Error, Hashable, Sendable {

        case emptyRecipients

        case multipart(IETF.RFC.`2046`.Multipart.Error)
    }
}

extension Email.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .emptyRecipients:
            return "Email must have at least one recipient in the 'to' field"

        case .multipart(let error):
            return "Failed to construct multipart body: \(error)"
        }
    }
}
