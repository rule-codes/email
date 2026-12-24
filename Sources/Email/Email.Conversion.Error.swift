public import IETF_RFC_2046
public import IETF_RFC_5322
public import IETF_RFC_6531

extension Email.Conversion {

    public enum Error: Swift::Error {

        case address(IETF.RFC.`6531`.Mailbox.ConversionError)

        case contentType(IETF.RFC.`2046`.Multipart.Error)

        case header(IETF.RFC.`5322`.Header.Value.Error)

        case headerField(IETF.RFC.`5322`.Header.Name)

        case message(IETF.RFC.`5322`.Message.Error)

        case messageID(IETF.RFC.`5322`.Message.ID.Error)
    }
}

extension Email.Conversion.Error: Swift.Equatable {}

extension Email.Conversion.Error: Swift.Hashable {}
