public import RFC_6531

extension IETF.RFC.`6531`.Mailbox {

    public init(_ emailAddress: Email.Address) {
        self = emailAddress.rfc6531
    }
}
