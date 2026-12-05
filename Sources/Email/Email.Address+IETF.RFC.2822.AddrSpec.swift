public import IETF_RFC_2822
import IETF_RFC_6531
import IETF_RFC_6531_RFC_2822

extension IETF.RFC.`2822`.AddrSpec {

    public init(_ emailAddress: Email.Address) throws(Error) {
        try self.init(emailAddress.rfc6531)
    }
}
