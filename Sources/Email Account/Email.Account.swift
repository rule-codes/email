public import Email
import IETF_RFC_6531

extension Email {

    public struct Account: Hashable, Sendable {

        public let address: Email.Address

        public init(_ text: some StringProtocol) throws(Error) {
            let lowercased = String(text).lowercased()
            guard lowercased.utf8.count <= Self.limit else {
                throw .length(lowercased.utf8.count)
            }
            guard lowercased.utf8.allSatisfy({ $0 > 0x20 && $0 != 0x7F }) else {
                throw .byte
            }
            let address: Email.Address
            do throws(IETF.RFC.`6531`.Mailbox.Error) {
                address = try Email.Address(lowercased)
            } catch {
                throw .address(error)
            }
            let localPart = "\(address.localPart)@"
            guard address.displayName == nil, lowercased.hasPrefix(localPart),
                !lowercased.dropFirst(localPart.count).contains(">")
            else {
                throw .displayName
            }
            guard address.address.utf8.count <= Self.limit else {
                throw .length(address.address.utf8.count)
            }
            self.address = address
        }
    }
}

extension Email.Account {

    public static let limit = 254
}

extension Email.Account: CustomStringConvertible {

    public var description: String { address.address }
}
