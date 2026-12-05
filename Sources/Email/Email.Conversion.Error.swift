public import IETF_RFC_5322
public import IETF_RFC_6531

extension Email.Conversion {

    public enum Error: Swift::Error, Sendable {

        case address(IETF.RFC.`6531`.Mailbox.ConversionError)

        case header(IETF.RFC.`5322`.Header.Value.Error)

        case message(IETF.RFC.`5322`.Message.Error)

        case messageID(IETF.RFC.`5322`.Message.ID.Error)
    }
}
