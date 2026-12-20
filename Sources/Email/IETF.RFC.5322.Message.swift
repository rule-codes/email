import ASCII
import Byte
import IETF_RFC_2045
import IETF_RFC_2046
import IETF_RFC_4648
public import IETF_RFC_5322
import IETF_RFC_6531

extension IETF.RFC.`5322`.Message {

    public init(from email: Email) throws(Email.Conversion.Error) {

        let from: IETF.RFC.`5322`.Mailbox
        let to: [IETF.RFC.`5322`.Mailbox]
        let cc: [IETF.RFC.`5322`.Mailbox]?
        let bcc: [IETF.RFC.`5322`.Mailbox]?
        let replyTo: IETF.RFC.`5322`.Mailbox?

        do {
            from = try IETF.RFC.`5322`.Mailbox(email.from)
            to = try email.to.map {
                (addr: Email.Address) throws(IETF.RFC.`6531`.Mailbox.ConversionError) -> IETF.RFC.`5322`.Mailbox in
                try IETF.RFC.`5322`.Mailbox(addr)
            }

            cc = try email.cc.map {
                (ccList: [Email.Address]) throws(IETF.RFC.`6531`.Mailbox.ConversionError) -> [IETF.RFC.`5322`.Mailbox] in
                try ccList.map {
                    (addr: Email.Address) throws(IETF.RFC.`6531`.Mailbox.ConversionError) -> IETF.RFC.`5322`.Mailbox in
                    try IETF.RFC.`5322`.Mailbox(addr)
                }
            }

            bcc = try email.bcc.map {
                (bccList: [Email.Address]) throws(IETF.RFC.`6531`.Mailbox.ConversionError) -> [IETF.RFC.`5322`.Mailbox] in
                try bccList.map {
                    (addr: Email.Address) throws(IETF.RFC.`6531`.Mailbox.ConversionError) -> IETF.RFC.`5322`.Mailbox in
                    try IETF.RFC.`5322`.Mailbox(addr)
                }
            }

            replyTo = try email.replyTo.map {
                (addr: Email.Address) throws(IETF.RFC.`6531`.Mailbox.ConversionError) -> IETF.RFC.`5322`.Mailbox in
                try IETF.RFC.`5322`.Mailbox(addr)
            }
        } catch {
            throw .address(error)
        }

        let messageId: IETF.RFC.`5322`.Message.ID
        do throws(IETF.RFC.`5322`.Message.ID.Error) {
            if let supplied = email.additionalHeaders[.messageId] {
                messageId = try IETF.RFC.`5322`.Message.ID(supplied.rawValue)
            } else {
                let randomBytes = (0..<16).map { _ in Byte(bitPattern: UInt8.random(in: 0...255)) }
                let hexBytes: [ASCII.Code] = IETF.RFC.`4648`.Base16.encode(randomBytes, case: .lower)
                let uniqueId = String(decoding: hexBytes.lazy.map(\.underlying), as: UTF8.self)
                messageId = try IETF.RFC.`5322`.Message.ID(uniqueId: uniqueId, domain: from.domain)
            }
        } catch {
            throw .messageID(error)
        }

        let bodyData = email.body.bytes

        var additionalHeaders = email.additionalHeaders.filter { $0.name != .messageId }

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
                from: from,
                to: to,
                cc: cc,
                bcc: bcc,
                replyTo: replyTo,
                date: email.date,
                subject: email.subject,
                messageId: messageId,
                body: bodyData,
                additionalHeaders: additionalHeaders
            )
        } catch {
            throw .message(error)
        }
    }
}
