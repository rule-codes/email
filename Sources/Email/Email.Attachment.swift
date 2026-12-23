public import Byte
public import IETF_RFC_2045
public import IETF_RFC_5322

extension Email {

    public struct Attachment: Sendable, Hashable {

        // swift-linter:disable:next raw concept
        // REASON: the name as its sender gave it, shown to the reader and never opened as given; looked at RFC_2183.Filename, which is ASCII only and refuses café.pdf, and Path.Component, which refuses separators and control characters a sender may send.
        public let filename: String?

        public let type: IETF.RFC.`2045`.ContentType

        public let content: [Byte]

        public let identifier: IETF.RFC.`5322`.Message.ID?

        public init(
            // swift-linter:disable:next raw concept
            // REASON: the name as its sender gave it, shown to the reader and never opened as given; see the property above.
            filename: String?,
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
