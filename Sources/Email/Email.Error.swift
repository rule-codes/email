public import IETF_RFC_2046
public import IETF_RFC_5322

extension Email {

    public enum Error: Swift::Error, Hashable {

        case emptyRecipients

        case multipart(IETF.RFC.`2046`.Multipart.Error)

        case statedHeader(IETF.RFC.`5322`.Header.Name)
    }
}

extension Email.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .emptyRecipients:
            return "Email must have at least one recipient in the 'to' field"

        case .multipart(let error):
            return "Failed to construct multipart body: \(error)"

        case .statedHeader(let name):
            return "The email states \(name) itself; it is not an additional header"
        }
    }
}
