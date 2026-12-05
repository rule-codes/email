#if EmailReceived
    public import Byte
    public import Email
    public import IETF_RFC_2045

    extension Email.Received {

        public struct Attachment: Sendable, Hashable {

            // swift-linter:disable:next raw concept
            // REASON: a sender's attachment name after decoding, shown to the reader and never opened as given; looked at RFC_2183.Filename, which is ASCII only and refuses the café.pdf this target's tests expect, and Path.Component, which refuses separators and control characters a sender may send.
            public let filename: String?

            /// The media type of the attachment, from its `Content-Type`.
            public let type: IETF.RFC.`2045`.ContentType

            public let content: [Byte]

            // swift-linter:disable:next raw concept
            // REASON: a sender's attachment name after decoding, shown to the reader and never opened as given; looked at RFC_2183.Filename, which is ASCII only and refuses the café.pdf this target's tests expect, and Path.Component, which refuses separators and control characters a sender may send.
            public init(filename: String?, type: IETF.RFC.`2045`.ContentType, content: [Byte]) {
                self.filename = filename
                self.type = type
                self.content = content
            }
        }
    }

    extension Email.Received.Attachment {

        @available(*, deprecated, renamed: "type")
        public var contentType: IETF.RFC.`2045`.ContentType { type }

        @available(*, deprecated, renamed: "init(filename:type:content:)")
        // swift-linter:disable:next raw concept
        // REASON: the forwarder of init(filename:type:content:); the filename is the sender's decoded name, as there.
        public init(filename: String?, contentType: IETF.RFC.`2045`.ContentType, content: [Byte]) {
            self.init(filename: filename, type: contentType, content: content)
        }
    }
#endif
