#if EmailAddress
    public import EmailAddress_Standard
    public import Email_Standard
    import RFC_6531

    extension Email {

        /// An email address used as an account: the whole address in lower case, at most 254 bytes, with no control or
        /// space byte and no display name.
        ///
        /// The local part is lowercased too. RFC 5321 keeps the local part case-sensitive, so this is a choice beyond the
        /// standard: two spellings that differ only in case name the same account.
        public struct Account: Hashable, Sendable {

            /// The address, lowercased.
            public let address: EmailAddress

            /// Reads `text` as an account. The text is lowercased first, and every check runs on the lowercased text.
            public init(_ text: some StringProtocol) throws(Error) {
                let lowercased = String(text).lowercased()
                guard lowercased.utf8.count <= Self.limit else {
                    throw .length(lowercased.utf8.count)
                }
                guard lowercased.utf8.allSatisfy({ $0 > 0x20 && $0 != 0x7F }) else {
                    throw .byte
                }
                let address: EmailAddress
                do throws(IETF.RFC.`6531`.Mailbox.Error) {
                    address = try EmailAddress(lowercased)
                } catch {
                    throw .address(error)
                }
                guard address.displayName == nil, address.address == lowercased else {
                    throw .displayName
                }
                self.address = address
            }
        }
    }

    extension Email.Account {

        /// The most bytes an account holds, as the path limit of RFC 5321 section 4.5.3.1.3 allows.
        public static let limit = 254
    }

    extension Email.Account: CustomStringConvertible {

        public var description: String { address.address }
    }
#endif
