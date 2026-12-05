#if EmailReceived
    public import Byte
    public import Email
    import IETF_RFC_2045
    public import IETF_RFC_2046
    import IETF_RFC_2183
    import IETF_RFC_2231
    import IETF_RFC_5322

    extension Email {

        public struct Received: Sendable, Hashable {

            public let entity: IETF.RFC.`2046`.Entity

            public init(entity: IETF.RFC.`2046`.Entity) {
                self.entity = entity
            }
        }
    }

    extension Email.Received {

        public init(_ bytes: some Swift::Collection<Byte>) {
            self.init(entity: IETF.RFC.`2046`.Entity(binary: bytes))
        }
    }

    extension Email.Received {

        public func header(_ name: String) -> String? {
            entity[name].map(Email.Received.Decoding.header)
        }

        public var subject: String? {
            header("Subject")
        }

    }

    extension Email.Received {
        public func addresses(_ name: String) -> [String] {
            guard entity.fields.filter({ $0.name.lowercased() == name.lowercased() }).count == 1,
                let raw = entity[name], let fields = Self.mailboxes(String(decoding: raw.map(\.bitPattern), as: UTF8.self))
            else { return [] }
            var result: [String] = []
            for field in fields {
                guard let address = Self.address(field), !address.contains("<"), !address.contains(">") else { return [] }
                do throws(IETF.RFC.`5322`.Mailbox.Error) {
                    result.append(try IETF.RFC.`5322`.Mailbox(address).address.lowercased())
                } catch {
                    return []
                }
            }
            return result
        }

        private static func mailboxes(_ raw: String) -> [String]? {
            var fields: [String] = []
            var field = ""
            var quoted = false
            var escaped = false
            var comments = 0
            var angle = false
            for character in raw {
                if escaped {
                    if comments == 0 { field.append(character) }
                    escaped = false
                    continue
                }
                if character == "\\", quoted || comments > 0 {
                    if comments == 0 { field.append(character) }
                    escaped = true
                    continue
                }
                if comments > 0 {
                    if character == "(" { comments += 1 }
                    if character == ")" { comments -= 1 }
                    continue
                }
                if character == "\"" {
                    quoted.toggle()
                    field.append(character)
                    continue
                }
                if !quoted {
                    if character == "(" {
                        comments = 1
                        continue
                    }
                    if character == "<" {
                        guard !angle else { return nil }
                        angle = true
                    }
                    if character == ">" {
                        guard angle else { return nil }
                        angle = false
                    }
                    if character == ",", !angle {
                        fields.append(field)
                        field = ""
                        continue
                    }
                    if character == ":" || character == ";" { return nil }
                }
                field.append(character)
            }
            guard !quoted, !escaped, comments == 0, !angle else { return nil }
            fields.append(field)
            return fields
        }

        private static func address(_ field: String) -> String? {
            var quoted = false
            var escaped = false
            var opening: String.Index?
            var closing: String.Index?
            for index in field.indices {
                let character = field[index]
                if escaped {
                    escaped = false
                    continue
                }
                if character == "\\", quoted {
                    escaped = true
                    continue
                }
                if character == "\"" {
                    quoted.toggle()
                    continue
                }
                if !quoted {
                    if character == "<" {
                        guard opening == nil else { return nil }
                        opening = index
                    }
                    if character == ">" {
                        guard closing == nil else { return nil }
                        closing = index
                    }
                }
            }
            let value: Substring
            if let opening, let closing {
                guard opening < closing, field[field.index(after: closing)...].allSatisfy(\.isWhitespace) else { return nil }
                value = field[field.index(after: opening)..<closing]
            } else {
                guard opening == nil, closing == nil else { return nil }
                value = field[...]
            }
            return String(value.drop(while: \.isWhitespace).reversed().drop(while: \.isWhitespace).reversed())
        }
    }

    extension Email.Received {

        public var text: String? {
            body("plain")
        }

        public var html: String? {
            body("html")
        }

        var leaves: [IETF.RFC.`2046`.Entity] {
            Self.leaves(entity)
        }

        static func leaves(_ entity: IETF.RFC.`2046`.Entity) -> [IETF.RFC.`2046`.Entity] {
            switch entity.body {
            case .discrete: [entity]
            case .multipart(let multipart): multipart.parts.flatMap(leaves)
            case .message(let inner): leaves(inner)
            }
        }

        func body(_ subtype: String) -> String? {
            leaves.first { leaf in
                leaf.contentType.type.lowercased() == "text"
                    && leaf.contentType.subtype.lowercased() == subtype
                    && !Self.isAttachment(leaf)
            }.flatMap { leaf in
                leaf.content.map { Email.Received.Decoding.text($0, charset: leaf.contentType.charset) }
            }
        }
    }

    extension Email.Received {

        public var undecodableAttachmentCount: Int {
            leaves.filter { Self.isAttachment($0) && $0.content == nil }.count
        }

        public var attachments: [Email.Received.Attachment] {
            leaves.filter(Self.isAttachment).compactMap { leaf in
                leaf.content.map { content in
                    Email.Received.Attachment(filename: Self.filename(leaf), type: leaf.contentType, content: content)
                }
            }
        }

        static func disposition(_ leaf: IETF.RFC.`2046`.Entity) -> IETF.RFC.`2183`.ContentDisposition? {
            leaf["Content-Disposition"].flatMap { value in
                do throws(IETF.RFC.`2183`.ContentDisposition.Error) {
                    return try IETF.RFC.`2183`.ContentDisposition(ascii: value)
                } catch {
                    return nil
                }
            }
        }

        static func isAttachment(_ leaf: IETF.RFC.`2046`.Entity) -> Bool {
            let disposition = Self.disposition(leaf)
            if disposition?.type == .attachment { return true }
            if leaf.contentType.isText { return filename(leaf) != nil && disposition != nil }
            return true
        }

        static func filename(_ leaf: IETF.RFC.`2046`.Entity) -> String? {
            let disposition = Self.disposition(leaf)
            let fromDisposition: [(name: String, value: String)] =
                (disposition?.filename.map { [(name: "filename", value: $0.value)] } ?? [])
                + (disposition?.parameters.extensionParameters.map { (name: $0.key.description, value: $0.value.description) } ?? [])
            let fromType = leaf.contentType.parameters.map { (name: $0.key.description, value: $0.value) }
            return parameter("filename", fromDisposition) ?? parameter("name", fromType)
        }

        static func parameter(_ name: String, _ pairs: [(name: String, value: String)]) -> String? {
            do throws(IETF.RFC.`2231`.Parameter.Error) {
                return try IETF.RFC.`2231`.Parameters(pairs)[name].map { parameter in
                    Email.Received.Decoding.header(
                        [Byte](utf8: Email.Received.Decoding.text(parameter.value, charset: parameter.charset))
                    )
                }
            } catch {
                return nil
            }
        }
    }
#endif
