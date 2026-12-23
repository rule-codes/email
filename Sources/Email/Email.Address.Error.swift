public import IETF_RFC_6531

extension Email.Address {

    public enum Error: Swift::Error, Equatable {
        case rfc6531(IETF.RFC.`6531`.Mailbox.Error)
    }
}

extension Email.Address.Error: CustomStringConvertible {

    public var description: String {
        switch self {
        case .rfc6531(let error):
            "Not representable as an RFC 6531 mailbox: " + error.description
        }
    }
}

extension Email.Address.Error: Swift.Hashable {}
