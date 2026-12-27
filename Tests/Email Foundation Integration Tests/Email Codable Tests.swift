import Email_Foundation_Integration
import Foundation
import IETF_RFC_2046
import IETF_RFC_5322
import IETF_RFC_6531
import Testing

@testable import Email

@Suite
struct `Codable Tests` {

    @Test
    func `A text email survives a JSON round trip`() throws {
        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            subject: "Welcome!",
            text: "Hello, World!",
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200)
        )

        let encoded = try JSONEncoder().encode(email)
        let decoded = try JSONDecoder().decode(Email.self, from: encoded)

        #expect(decoded == email)
    }

    @Test
    func `A multipart email survives a JSON round trip`() throws {
        let multipart = try IETF.RFC.`2046`.Multipart.alternative(
            textContent: "Plain text version",
            htmlContent: "<p>HTML version</p>"
        )

        let email = try Email(
            to: [Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("recipient@example.com"))],
            from: Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("sender@example.com")),
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
            subject: "Newsletter",
            body: .multipart(multipart)
        )

        let encoded = try JSONEncoder().encode(email)
        let decoded = try JSONDecoder().decode(Email.self, from: encoded)

        #expect(decoded == email)
    }

    @Test
    func `An HTML body survives a JSON round trip`() throws {
        let body: Email.Body = .html("<p>Grüße</p>")

        let decoded = try JSONDecoder().decode(Email.Body.self, from: try JSONEncoder().encode(body))

        #expect(decoded == body)
    }

    @Test
    func `the optional addresses are written when given, and read when missing or null`() throws {
        let plain = try Email(
            to: [try Email.Address("to@example.com")],
            from: try Email.Address("from@example.com"),
            date: .init(secondsSinceEpoch: 0),
            subject: "s",
            body: "x"
        )
        let full = try Email(
            to: plain.to,
            from: plain.from,
            replyTo: try Email.Address("reply@example.com"),
            cc: [try Email.Address("cc@example.com")],
            bcc: [try Email.Address("bcc@example.com")],
            date: plain.date,
            subject: plain.subject,
            body: plain.body
        )
        let text = String(decoding: try JSONEncoder().encode(plain), as: UTF8.self)
        let null = #"{"replyTo":null,"cc":null,"bcc":null,"# + text.dropFirst()

        #expect(["replyTo", "\"cc\"", "bcc"].allSatisfy { !text.contains($0) })
        #expect(try JSONDecoder().decode(Email.self, from: Data(text.utf8)) == plain)
        #expect(try JSONDecoder().decode(Email.self, from: Data(null.utf8)) == plain)
        #expect(try JSONDecoder().decode(Email.self, from: try JSONEncoder().encode(full)) == full)
    }
}
