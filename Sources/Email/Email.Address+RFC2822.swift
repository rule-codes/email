public import RFC_2822
import RFC_6531
import RFC_6531_RFC_2822

extension Email.Address {

    public init(_ addrSpec: IETF.RFC.`2822`.AddrSpec) throws(Error) {
        let mailbox: IETF.RFC.`6531`.Mailbox
        do throws(IETF.RFC.`6531`.Mailbox.Error) {
            mailbox = try IETF.RFC.`6531`.Mailbox(addrSpec)
        } catch {
            throw .rfc6531(error)
        }
        self.init(canonical: mailbox)
    }
}

extension IETF.RFC.`2822`.AddrSpec {

    public init(_ emailAddress: Email.Address) throws(Error) {
        try self.init(emailAddress.rfc6531)
    }
}
