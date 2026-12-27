import Binary
import Byte
import IETF_RFC_2045
import IETF_RFC_2046
import IETF_RFC_5322
import IETF_RFC_6531
import Testing

@testable import Email

@Suite
struct `IETF.RFC.5322.Message Tests` {

    static func message(
        _ body: Email.Body = "x",
        _ headers: [(IETF.RFC.`5322`.Header.Name, String)] = []
    ) throws -> IETF.RFC.`5322`.Message {
        let fields = try headers.map { IETF.RFC.`5322`.Header(name: $0.0, value: try .init($0.1)) }
        return try .init(from: try Email.Body.Sent.email(body: body, additionalHeaders: .init(fields)))
    }

    @Test
    func `a letter is written field by field`() throws {
        let email = try Email(
            to: [try Email.Address("to@example.com"), try Email.Address("Jane <jane@example.com>")],
            from: try Email.Address("from@example.com"),
            replyTo: try Email.Address("reply@example.com"),
            cc: [try Email.Address("cc@example.com")],
            date: .init(secondsSinceEpoch: 0),
            subject: "Hello",
            body: "one\ntwo",
            additionalHeaders: [
                .init(name: .messageId, value: try .init("<1@example.com>")),
                .init(name: .inReplyTo, value: try .init("<0@example.com>")),
                .init(name: .comments, value: try .init("a note")),
                .init(name: .xMailer, value: try .init("mailer")),
            ]
        )

        let written = String(try IETF.RFC.`5322`.Message(from: email))

        #expect(
            written
                == [
                    "From: from@example.com",
                    "To: to@example.com, Jane <jane@example.com>",
                    "Cc: cc@example.com",
                    "Reply-To: reply@example.com",
                    "Subject: Hello",
                    "Date: Thu, 01 Jan 1970 00:00:00 +0000",
                    "Message-ID: <1@example.com>",
                    "In-Reply-To: <0@example.com>",
                    "Comments: a note",
                    "MIME-Version: 1.0",
                    "X-Mailer: mailer",
                    "Content-Type: text/plain; charset=UTF-8",
                    "Content-Transfer-Encoding: 7bit",
                    "",
                    "one",
                    "two",
                ].joined(separator: "\r\n")
        )
    }

    @Test
    func `a stated MIME version is not written twice`() throws {
        let message = try Self.message("x", [(.mimeVersion, "1.0")])

        #expect(message.additionalHeaders.values(for: .mimeVersion).map(\.rawValue) == ["1.0"])
    }

    @Test
    func `each letter gets an identifier of its own, of 32 hexadecimal digits`() throws {
        let first = try #require(try Self.message().messageId)
        let second = try #require(try Self.message().messageId)

        #expect(first != second)
        #expect(first.idLeft.utf8.count == 32)
        #expect(first.idLeft.allSatisfy { "0123456789abcdef".contains($0) })
        #expect(first.idRight == "example.com")
    }

    @Test(arguments: ["from", "to", "cc", "bcc", "reply"])
    func `an internationalized address in any field is refused`(field: String) throws {
        let ascii = try Email.Address("a@example.com")
        let other = try Email.Address("用户@example.com")
        let email = try Email(
            to: [field == "to" ? other : ascii],
            from: field == "from" ? other : ascii,
            replyTo: field == "reply" ? other : ascii,
            cc: [field == "cc" ? other : ascii],
            bcc: [field == "bcc" ? other : ascii],
            date: .init(secondsSinceEpoch: 0),
            subject: "s",
            body: "x"
        )

        #expect(throws: Email.Conversion.Error.address(.nonASCIICharacters)) {
            try IETF.RFC.`5322`.Message(from: email)
        }
    }

    @Test(arguments: [IETF.RFC.`5322`.Header.Name.sender, .inReplyTo, .references])
    func `a field that stands once is refused twice`(name: IETF.RFC.`5322`.Header.Name) {
        #expect(throws: Email.Conversion.Error.message(.repeatedHeader(name))) {
            try Self.message("x", [(name, "<a@example.com>"), (name, "<b@example.com>")])
        }
    }

    @Test(arguments: ["nobody", "Team: a@example.com, b@example.com;"])
    func `a sender that is not one mailbox is refused`(sender: String) {
        #expect(throws: Email.Conversion.Error.headerField(.sender)) {
            try Self.message("x", [(.sender, sender)])
        }
    }

    @Test(arguments: ["\"open", "one, two; three"])
    func `keywords that are no list of phrases are refused`(keywords: String) {
        #expect(throws: Email.Conversion.Error.headerField(.keywords)) {
            try Self.message("x", [(.keywords, keywords)])
        }
    }

    @Test
    func `a reference that is no identifier is refused`() {
        #expect {
            try Self.message("x", [(.references, "<none>")])
        } throws: { error in
            guard case .messageID = error as? Email.Conversion.Error else { return false }
            return true
        }
    }

    @Test
    func `a body that a message cannot hold is refused`() {
        #expect(throws: Email.Conversion.Error.message(.nullInBody)) { try Self.message("\u{0}") }
    }

    @Test
    func `a comment with a control character, as an old message may hold, is not written`() throws {
        let email = try Email.Body.Sent.email(
            body: "x",
            additionalHeaders: [try IETF.RFC.`5322`.Header("Comments: a\u{1}b")]
        )

        #expect(throws: Email.Conversion.Error.message(.ungenerableHeader(.comments))) {
            try IETF.RFC.`5322`.Message(from: email)
        }
    }

    @Test
    func `a multipart subtype that is no name is refused`() throws {
        let part = IETF.RFC.`2046`.BodyPart(contentType: .textPlainUTF8, text: "x")
        let body = Email.Body.multipart(try .init(subtype: .init("a b"), parts: [part], boundary: .init("b")))

        #expect(throws: Email.Conversion.Error.contentType(.invalidSubtype("a b"))) { try Self.message(body) }
    }
}
