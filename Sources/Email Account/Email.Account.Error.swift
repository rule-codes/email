#if EmailAddress
    public import Email_Standard
    public import RFC_6531

    extension Email.Account {

        public enum Error: Swift.Error, Equatable, Sendable {

            /// The lowercased address holds this many bytes, more than ``Email/Account/limit``.
            case length(Int)

            /// The address holds a control byte or a space.
            case byte

            /// The address is not a valid email address.
            case address(IETF.RFC.`6531`.Mailbox.Error)

            /// The address is written with a display name or angle brackets, not as the bare address.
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
#endif
