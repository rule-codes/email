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
            guard entity.fields.count(where: { Self.isSameName($0.name, name) }) == 1, let raw = entity[name] else { return [] }
            return Self.mailboxes(String(decoding: raw.lazy.map(\.bitPattern), as: UTF8.self)) ?? []
        }

        private static func isSameName(_ name: String, _ other: String) -> Bool {
            name.utf8.lazy.map(lowercased).elementsEqual(other.utf8.lazy.map(lowercased))
        }

        private static func lowercased(_ unit: UInt8) -> UInt8 {
            (0x41...0x5A).contains(unit) ? unit + 0x20 : unit
        }

        private static func mailbox(_ field: String) -> String? {
            guard let address = address(field), address.contains("@"), !address.contains("<"), !address.contains(">") else { return nil }
            do throws(IETF.RFC.`5322`.Mailbox.Error) {
                return try IETF.RFC.`5322`.Mailbox(address).address.lowercased()
            } catch {
                return nil
            }
        }

        private static func mailboxes(_ raw: String) -> [String]? {
            var addresses: [String] = []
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
                        guard let address = mailbox(field) else { return nil }
                        addresses.append(address)
                        field = ""
                        continue
                    }
                    if character == ":" || character == ";" { return nil }
                }
                field.append(character)
            }
            guard !quoted, !escaped, comments == 0, !angle else { return nil }
            guard let address = mailbox(field) else { return nil }
            addresses.append(address)
            return addresses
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
            var value: Substring
            if let opening, let closing {
                guard opening < closing, field[field.index(after: closing)...].allSatisfy(\.isWhitespace) else { return nil }
                value = field[field.index(after: opening)..<closing]
            } else {
                guard opening == nil, closing == nil else { return nil }
                value = Substring(field)
            }
            value = value.drop(while: \.isWhitespace)
            while value.last?.isWhitespace == true { value.removeLast() }
            return String(value)
        }
    }

    extension Email.Received {

        public var text: String? {
            body("plain")
        }

        public var html: String? {
            body("html")
        }

        static func forEachLeaf(of entity: IETF.RFC.`2046`.Entity, _ body: (IETF.RFC.`2046`.Entity) -> Void) {
            switch entity.body {
            case .discrete: body(entity)
            case .multipart(let multipart): for part in multipart.parts { forEachLeaf(of: part, body) }
            case .message(let inner): forEachLeaf(of: inner, body)
            }
        }

        static func firstLeaf(
            of entity: IETF.RFC.`2046`.Entity,
            where isWanted: (IETF.RFC.`2046`.Entity) -> Bool
        ) -> IETF.RFC.`2046`.Entity? {
            switch entity.body {
            case .discrete:
                return isWanted(entity) ? entity : nil

            case .multipart(let multipart):
                for part in multipart.parts {
                    if let leaf = firstLeaf(of: part, where: isWanted) { return leaf }
                }
                return nil

            case .message(let inner):
                return firstLeaf(of: inner, where: isWanted)
            }
        }

        func body(_ subtype: String) -> String? {
            Self.firstLeaf(of: entity) { leaf in
                leaf.contentType.isText
                    && leaf.contentType.subtype.description == subtype
                    && !Self.isAttachment(leaf)
            }.flatMap { leaf in
                leaf.content.map { Email.Received.Decoding.text($0, charset: leaf.contentType.charset) }
            }
        }
    }

    extension Email.Received {

        public var undecodableAttachmentCount: Int {
            var count = 0
            Self.forEachLeaf(of: entity) { leaf in
                if Self.isAttachment(leaf), leaf.content == nil { count += 1 }
            }
            return count
        }

        public var attachments: [Email.Received.Attachment] {
            var attachments: [Email.Received.Attachment] = []
            Self.forEachLeaf(of: entity) { leaf in
                guard Self.isAttachment(leaf), let content = leaf.content else { return }
                attachments.append(.init(filename: Self.filename(leaf), type: leaf.contentType, content: content))
            }
            return attachments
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
            if leaf.contentType.isText { return disposition != nil && filename(leaf) != nil }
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
