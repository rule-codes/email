import Binary
import Byte
import IETF_RFC_2046
import IETF_RFC_5322
import IETF_RFC_6531
import Testing

@testable import Email

@Suite
struct `Conversion Tests` {

    @Test
    func `Convert simple text email to RFC 5322 Message`() throws {
        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "Test Email",
            body: "Hello, World!"
        )

        let message = try IETF.RFC.`5322`.Message(from: email)

        #expect(message.from.address == "sender@example.com")
        #expect(message.to.count == 1)
        #expect(message.to[0].address == "recipient@example.com")
        #expect(message.subject == "Test Email")
        #expect(String(decoding: message.body, as: UTF8.self) == "Hello, World!")

        let rendered = String(message)
        #expect(rendered.contains("From: sender@example.com"))
        #expect(rendered.contains("To: recipient@example.com"))
        #expect(rendered.contains("Subject: Test Email"))
        #expect(rendered.contains("Hello, World!"))
    }

    @Test
    func `Convert HTML email to RFC 5322 Message`() throws {
        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "HTML Test",
            body: .html("<h1>Hello, World!</h1>")
        )

        let message = try IETF.RFC.`5322`.Message(from: email)

        #expect(String(decoding: message.body, as: UTF8.self).contains("<h1>Hello, World!</h1>"))

        let rendered = String(message)
        #expect(rendered.contains("MIME-Version: 1.0\r\nContent-Type: text/html"))
        #expect(rendered.contains("<h1>Hello, World!</h1>"))
    }

    @Test
    func `Convert multipart email to RFC 5322 Message`() throws {
        let multipart = try IETF.RFC.`2046`.Multipart.alternative(
            textContent: "Plain text version",
            htmlContent: "<p>HTML version</p>"
        )

        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "Multipart Test",
            body: .multipart(multipart)
        )

        let message = try IETF.RFC.`5322`.Message(from: email)

        let rendered = String(message)
        #expect(rendered.contains("Content-Type: multipart/alternative"))
        #expect(rendered.contains("Plain text version"))
        #expect(rendered.contains("<p>HTML version</p>"))
    }

    @Test
    func `Convert email with CC and Reply-To`() throws {
        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            replyTo: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("reply@example.com")),
            cc: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("cc@example.com"))],
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "Test with CC",
            body: "Test body"
        )

        let message = try IETF.RFC.`5322`.Message(from: email)

        #expect(message.replyTo?.address == "reply@example.com")
        #expect(message.cc?.count == 1)
        #expect(message.cc?[0].address == "cc@example.com")

        let rendered = String(message)
        #expect(rendered.contains("Reply-To: reply@example.com"))
        #expect(rendered.contains("Cc: cc@example.com"))
    }

    @Test
    func `Convert email with custom headers`() throws {
        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "Test",
            body: "Test",
            additionalHeaders: [
                .init(
                    name: .init(__unchecked: (), rawValue: "X-Custom-Header"),
                    value: try .init("custom-value")
                ),
                .init(name: .xPriority, value: 1),
            ]
        )

        let message = try IETF.RFC.`5322`.Message(from: email)

        let rendered = String(message)
        #expect(rendered.contains("X-Custom-Header: custom-value"))
        #expect(rendered.contains("X-Priority: 1"))
    }

    @Test
    func `Message-ID is generated if not provided`() throws {
        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "Test",
            body: "Test"
        )

        let message = try IETF.RFC.`5322`.Message(from: email)

        #expect(message.messageId.description.hasPrefix("<"))
        #expect(message.messageId.description.hasSuffix("@example.com>"))
        #expect(message.messageId.description.contains("@"))
    }

    @Test
    func `Message-ID from additional headers is kept`() throws {
        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "Test",
            body: "Test",
            additionalHeaders: [
                .init(name: .messageId, value: try .init("<thread-42@example.org>"))
            ]
        )

        let message = try IETF.RFC.`5322`.Message(from: email)

        #expect(message.messageId.description == "<thread-42@example.org>")
        let rendered = String(message)
        #expect(rendered.split(separator: "\r\n").filter { $0.hasPrefix("Message-ID:") }.count == 1)
    }

    @Test
    func `Invalid Message-ID in additional headers is refused`() throws {
        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "Test",
            body: "Test",
            additionalHeaders: [
                .init(name: .messageId, value: try .init("no-at-sign"))
            ]
        )

        #expect(throws: Email.Conversion.Error.self) {
            try IETF.RFC.`5322`.Message(from: email)
        }
    }

    @Test
    func `Non-ASCII text body is declared 8bit in the rendered message`() throws {
        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "Test",
            body: .text("Grüße")
        )

        let rendered = String(try IETF.RFC.`5322`.Message(from: email))

        #expect(rendered.contains("Content-Transfer-Encoding: 8bit"))
        #expect(!rendered.contains("Content-Transfer-Encoding: 7bit"))
    }

    @Test
    func `Rendered message carries the envelope headers and the header-body separator`() throws {
        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "Test Email",
            body: "Hello, World!"
        )

        let message = try IETF.RFC.`5322`.Message(from: email)
        let emlContent = String(message)

        #expect(emlContent.contains("From: "))
        #expect(emlContent.contains("To: "))
        #expect(emlContent.contains("Subject: "))
        #expect(emlContent.contains("Date: "))
        #expect(emlContent.contains("Message-ID: "))
        #expect(emlContent.contains("\r\n\r\n"))
    }

    @Test
    func `every recipient and the reply address reach the message and the debug description`() throws {
        let email = try Email(
            to: [try Email.Address("to@example.com")],
            from: try Email.Address("from@example.com"),
            replyTo: try Email.Address("reply@example.com"),
            cc: [try Email.Address("cc@example.com"), try Email.Address("cc2@example.com")],
            bcc: [try Email.Address("bcc@example.com")],
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "All",
            body: "Hello"
        )

        let message = try IETF.RFC.`5322`.Message(from: email)

        #expect(message.cc?.map(\.address) == ["cc@example.com", "cc2@example.com"])
        #expect(message.bcc?.map(\.address) == ["bcc@example.com"])
        #expect(
            email.debugDescription
                == "From: from@example.com To: to@example.com Reply-To: reply@example.com "
                + "CC: cc@example.com, cc2@example.com BCC: bcc@example.com Subject: \"All\""
        )
    }

    @Test
    func `errors describe what failed`() throws {
        #expect(Email.Error.emptyRecipients.description.contains("at least one recipient"))
        #expect(Email.Error.multipart(.emptyParts).description.hasPrefix("Failed to construct multipart body"))
        #expect(
            Email.Address.Error.rfc6531(.missingAtSign).description
                .hasPrefix("Not representable as an RFC 6531 mailbox: ")
        )
    }
}
