public import IETF_RFC_5322
public import IETF_RFC_6531

extension IETF.RFC.`5322`.Mailbox {

    public init(_ emailAddress: Email.Address) throws(IETF.RFC.`6531`.Mailbox.ConversionError) {
        self = try emailAddress.rfc6531.rfc5322
    }
}
