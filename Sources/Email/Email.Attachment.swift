public import Byte
public import IETF_RFC_2045
public import IETF_RFC_5322

extension Email {

    public struct Attachment: Sendable, Hashable {

        public let filename: Filename?

        public let type: IETF.RFC.`2045`.ContentType

        public let content: [Byte]

        public let identifier: IETF.RFC.`5322`.Message.ID?

        public init(
            filename: Filename?,
            type: IETF.RFC.`2045`.ContentType,
            content: [Byte],
            identifier: IETF.RFC.`5322`.Message.ID? = nil
        ) {
            self.filename = filename
            self.type = type
            self.content = content
            self.identifier = identifier
        }
    }
}
