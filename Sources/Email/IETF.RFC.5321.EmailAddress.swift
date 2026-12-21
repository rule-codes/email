public import IETF_RFC_5321
public import IETF_RFC_6531

extension IETF.RFC.`5321`.EmailAddress {

    public init(_ emailAddress: Email.Address) throws(IETF.RFC.`6531`.Mailbox.ConversionError) {
        try self.init(emailAddress.rfc6531)
    }
}
