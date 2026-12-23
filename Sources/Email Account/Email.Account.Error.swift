public import Email
public import IETF_RFC_6531

extension Email.Account {

    public enum Error: Swift.Error, Equatable {

        case length(Int)

        case byte

        case address(IETF.RFC.`6531`.Mailbox.Error)

        case displayName
    }
}

extension Email.Account.Error: CustomStringConvertible {

    public var description: String {
        switch self {
        case .length(let count):
            "An account holds at most \(Email.Account.limit) bytes, not \(count)"

        case .byte:
            "An account holds no control byte and no space"

        case .address(let error):
            "Not a valid email address: \(error)"

        case .displayName:
            "An account is the bare address, without a display name or angle brackets"
        }
    }
}

extension Email.Account.Error: Swift.Hashable {}
