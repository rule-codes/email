#if EmailReceived
    public import Byte
    public import Email
    import IETF_RFC_2045
    public import IETF_RFC_2046
    import IETF_RFC_2183
    import IETF_RFC_2231
    import IETF_RFC_5322
    import IETF_RFC_6531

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
            do throws(IETF.RFC.`6531`.Mailbox.Error) {
                let mailbox = try IETF.RFC.`6531`.Mailbox(address)
                return (address.utf8.allSatisfy { $0 < 0x80 } ? mailbox.address : address).lowercased()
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
            var group = false
            var closed = false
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
                        if !(closed || group) || !isBlank(field) {
                            guard !closed, let address = mailbox(field) else { return nil }
                            addresses.append(address)
                        }
                        closed = false
                        field = ""
                        continue
                    }
                    if character == ":", !angle {
                        guard !group, !closed, !isBlank(field) else { return nil }
                        group = true
                        field = ""
                        continue
                    }
                    if character == ";", !angle {
                        guard group else { return nil }
                        if !isBlank(field) {
                            guard let address = mailbox(field) else { return nil }
                            addresses.append(address)
                        }
                        group = false
                        closed = true
                        field = ""
                        continue
                    }
                }
                field.append(character)
            }
            guard !quoted, !escaped, comments == 0, !angle, !group else { return nil }
            if closed { return isBlank(field) ? addresses : nil }
            guard let address = mailbox(field) else { return nil }
            addresses.append(address)
            return addresses
        }

        private static func isBlank(_ field: String) -> Bool {
            field.allSatisfy(\.isWhitespace)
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

        public var attachments: [Email.Attachment] {
            var attachments: [Email.Attachment] = []
            Self.forEachLeaf(of: entity) { leaf in
                guard Self.isAttachment(leaf), let content = leaf.content else { return }
                attachments.append(
                    .init(
                        filename: Self.filename(leaf).map { Email.Attachment.Filename($0) },
                        type: leaf.contentType,
                        content: content,
                        identifier: Self.identifier(leaf)
                    )
                )
            }
            return attachments
        }

        static func identifier(_ leaf: IETF.RFC.`2046`.Entity) -> IETF.RFC.`5322`.Message.ID? {
            guard Self.disposition(leaf) != .attachment, let value = leaf["Content-ID"] else { return nil }
            do throws(IETF.RFC.`5322`.Message.ID.Error) {
                return try IETF.RFC.`5322`.Message.ID(ascii: value)
            } catch {
                return nil
            }
        }

        static func disposition(_ leaf: IETF.RFC.`2046`.Entity) -> IETF.RFC.`2183`.DispositionType? {
            leaf["Content-Disposition"].flatMap { value in
                var type = value.prefix { $0.bitPattern != 0x3B }
                while type.last?.bitPattern == 0x20 || type.last?.bitPattern == 0x09 { type.removeLast() }
                do throws(IETF.RFC.`2183`.DispositionType.Error) {
                    return try IETF.RFC.`2183`.DispositionType(ascii: type)
                } catch {
                    return nil
                }
            }
        }

        static func isAttachment(_ leaf: IETF.RFC.`2046`.Entity) -> Bool {
            let disposition = Self.disposition(leaf)
            if disposition == .attachment { return true }
            guard leaf.contentType.isText else { return true }
            guard filename(leaf) != nil else { return false }
            return disposition != nil || !["plain", "html"].contains(leaf.contentType.subtype.description)
        }

        static func filename(_ leaf: IETF.RFC.`2046`.Entity) -> String? {
            parameter("filename", leaf["Content-Disposition"]) ?? parameter("name", leaf["Content-Type"])
        }

        static func parameter(_ name: String, _ field: [Byte]?) -> String? {
            guard let field else { return nil }
            let pairs = IETF.RFC.`2045`.Parameter.attributes(field).filter { pair in
                pair.name.prefix { $0 != "*" }.lowercased() == name
            }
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
