import ASCII
import Byte
import Cursor
import IETF_RFC_2045
import IETF_RFC_2046
import IETF_RFC_4648
public import IETF_RFC_5322
import IETF_RFC_6531

extension IETF.RFC.`5322`.Message {

    public init(from email: Email) throws(Email.Conversion.Error) {

        let from: IETF.RFC.`5322`.Mailbox
        let to: [IETF.RFC.`5322`.Mailbox]
        let cc: [IETF.RFC.`5322`.Mailbox]
        let bcc: [IETF.RFC.`5322`.Mailbox]
        let replyTo: IETF.RFC.`5322`.Mailbox?

        do throws(IETF.RFC.`6531`.Mailbox.ConversionError) {
            from = try IETF.RFC.`5322`.Mailbox(email.from)
            to = try Self.mailboxes(email.to)
            cc = try Self.mailboxes(email.cc ?? [])
            bcc = try Self.mailboxes(email.bcc ?? [])
            replyTo = try email.replyTo.map {
                (address: Email.Address) throws(IETF.RFC.`6531`.Mailbox.ConversionError) -> IETF.RFC.`5322`.Mailbox in
                try IETF.RFC.`5322`.Mailbox(address)
            }
        } catch {
            throw .address(error)
        }

        let messageId: IETF.RFC.`5322`.Message.ID
        do throws(IETF.RFC.`5322`.Message.ID.Error) {
            if let supplied = email.additionalHeaders[.messageId] {
                messageId = try IETF.RFC.`5322`.Message.ID(supplied.rawValue)
            } else {
                var generator = SystemRandomNumberGenerator()
                let randomBytes = (0..<16).map { _ in Byte(bitPattern: UInt8(truncatingIfNeeded: generator.next())) }
                let hexBytes: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode(randomBytes, case: .lower)
                let uniqueId = String(decoding: hexBytes.lazy.map { $0.underlying }, as: UTF8.self)
                messageId = try IETF.RFC.`5322`.Message.ID(uniqueId: uniqueId, domain: from.domain)
            }
        } catch {
            throw .messageID(error)
        }

        let bodyData = email.body.bytes

        let sender = try Self.sender(of: email.additionalHeaders)
        let originator: IETF.RFC.`5322`.Message.Originator
        do throws(IETF.RFC.`5322`.Message.Originator.Error) {
            originator = try .init(from: .init([.mailbox(from)]), sender: sender)
        } catch {
            throw .headerField(.sender)
        }

        let destination: IETF.RFC.`5322`.Message.Destination
        do throws(IETF.RFC.`5322`.Message.Destination.Error) {
            destination = try .init(to: Self.list(to), cc: Self.list(cc), bcc: Self.list(bcc))
        } catch {
            switch error {
            case .emptyTo: throw .message(.emptyField(.to))
            case .emptyCc: throw .message(.emptyField(.cc))
            }
        }

        let inReplyTo = try Self.identifiers(.inReplyTo, of: email.additionalHeaders)
        let references = try Self.identifiers(.references, of: email.additionalHeaders)
        let comments = try Self.values(.comments, of: email.additionalHeaders)
        let keywords = try Self.keywords(of: email.additionalHeaders)

        let lifted: Swift::Set<IETF.RFC.`5322`.Header.Name> = [
            .messageId, .sender, .inReplyTo, .references, .comments, .keywords,
        ]
        var additionalHeaders = email.additionalHeaders.filter { !lifted.contains($0.name) }

        let contentType: IETF.RFC.`2045`.ContentType
        do throws(IETF.RFC.`2046`.Multipart.Error) {
            contentType = try email.body.contentType
        } catch {
            throw .contentType(error)
        }

        do throws(IETF.RFC.`5322`.Header.Value.Error) {
            if additionalHeaders[.mimeVersion] == nil {
                additionalHeaders.insert(try IETF.RFC.`5322`.Header(IETF.RFC.`2045`.MIMEVersion.current), at: 0)
            }
            let contentTypeValue = try IETF.RFC.`5322`.Header.Value(
                contentType.description
            )
            additionalHeaders.append(
                .init(name: .contentType, value: contentTypeValue)
            )
            if let encoding = email.body.transferEncoding {
                let encodingValue = try IETF.RFC.`5322`.Header.Value(encoding.description)
                additionalHeaders.append(
                    .init(name: .contentTransferEncoding, value: encodingValue)
                )
            }
        } catch {
            throw .header(error)
        }

        do throws(IETF.RFC.`5322`.Message.Error) {
            try self.init(
                originator: originator,
                replyTo: replyTo.map { .init([.mailbox($0)]) },
                destination: destination,
                date: email.date,
                subject: email.subject,
                messageId: messageId,
                inReplyTo: inReplyTo,
                references: references,
                comments: comments,
                keywords: keywords,
                additionalHeaders: additionalHeaders,
                body: bodyData
            )
        } catch {
            throw .message(error)
        }
    }
}

extension IETF.RFC.`5322`.Message {

    private static func mailboxes(
        _ addresses: [Email.Address]
    ) throws(IETF.RFC.`6531`.Mailbox.ConversionError) -> [IETF.RFC.`5322`.Mailbox] {
        try addresses.map {
            (address: Email.Address) throws(IETF.RFC.`6531`.Mailbox.ConversionError) -> IETF.RFC.`5322`.Mailbox in
            try IETF.RFC.`5322`.Mailbox(address)
        }
    }

    private static func list(_ mailboxes: [IETF.RFC.`5322`.Mailbox]) -> IETF.RFC.`5322`.Address.List? {
        mailboxes.isEmpty ? nil : .init(mailboxes.map { .mailbox($0) })
    }

    private static func values(
        _ name: IETF.RFC.`5322`.Header.Name,
        of headers: IETF.RFC.`5322`.Headers
    ) throws(Email.Conversion.Error) -> [String] {
        let values = headers.values(for: name)
        guard values.allSatisfy({ $0.isGenerable }) else { throw .message(.ungenerableHeader(name)) }
        return values.map { $0.description }
    }

    private static func sender(
        of headers: IETF.RFC.`5322`.Headers
    ) throws(Email.Conversion.Error) -> IETF.RFC.`5322`.Address? {
        let values = try Self.values(.sender, of: headers)
        guard values.count <= 1 else { throw .message(.repeatedHeader(.sender)) }
        guard let value = values.first else { return nil }
        do throws(IETF.RFC.`5322`.Mailbox.Error) {
            return try .init(value)
        } catch {
            throw .headerField(.sender)
        }
    }

    private static func identifiers(
        _ name: IETF.RFC.`5322`.Header.Name,
        of headers: IETF.RFC.`5322`.Headers
    ) throws(Email.Conversion.Error) -> IETF.RFC.`5322`.Message.ID.List? {
        let values = try Self.values(name, of: headers)
        guard values.count <= 1 else { throw .message(.repeatedHeader(name)) }
        guard let value = values.first else { return nil }
        do throws(IETF.RFC.`5322`.Message.ID.Error) {
            return try .init(value)
        } catch {
            throw .messageID(error)
        }
    }

    private static func keywords(
        of headers: IETF.RFC.`5322`.Headers
    ) throws(Email.Conversion.Error) -> [IETF.RFC.`5322`.Phrase.List] {
        var keywords: [IETF.RFC.`5322`.Phrase.List] = []
        for value in try Self.values(.keywords, of: headers) {
            var input = ArraySlice<Byte>(value.utf8.lazy.map(Byte.init(bitPattern:)))
            let list: IETF.RFC.`5322`.Phrase.List
            do throws(IETF.RFC.`5322`.Token.Error) {
                list = try .read(&input)
            } catch {
                throw .headerField(.keywords)
            }
            guard input.isEmpty else { throw .headerField(.keywords) }
            keywords.append(list)
        }
        return keywords
    }
}
