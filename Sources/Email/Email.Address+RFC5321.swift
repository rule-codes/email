public import RFC_5321
public import RFC_6531

extension Email.Address {

    public init(rfc5321: IETF.RFC.`5321`.EmailAddress) throws(Error) {
        let mailbox: IETF.RFC.`6531`.Mailbox
        do throws(IETF.RFC.`6531`.Mailbox.Error) {
            mailbox = try IETF.RFC.`6531`.Mailbox(rfc5321)
        } catch {
            throw .rfc6531(error)
        }
        self.init(canonical: mailbox)
    }
}

extension IETF.RFC.`5321`.EmailAddress {

    public init(_ emailAddress: Email.Address) throws(IETF.RFC.`6531`.Mailbox.ConversionError) {
        try self.init(emailAddress.rfc6531)
    }
}
