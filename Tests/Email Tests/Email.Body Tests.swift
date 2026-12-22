import Binary
import Byte
import IETF_RFC_2045
import IETF_RFC_2046
import IETF_RFC_5322
import Testing

@testable import Email

extension Email.Body {
    @Suite struct Encoding {
        @Suite struct Unit {
            @Test
            func `ASCII text declares 7bit`() {
                let body: Email.Body = .text("Hello, World!")

                #expect(body.transferEncoding == .sevenBit)
            }

            @Test
            func `UTF-8 text outside ASCII declares 8bit`() {
                let body: Email.Body = .text("Grüße")

                #expect(body.transferEncoding == .eightBit)
            }

            @Test
            func `ASCII HTML declares 7bit`() {
                let body: Email.Body = .html("<p>Hello</p>")

                #expect(body.transferEncoding == .sevenBit)
            }

            @Test
            func `UTF-8 HTML outside ASCII declares 8bit`() {
                let body: Email.Body = .html("<p>日本語</p>")

                #expect(body.transferEncoding == .eightBit)
            }

            @Test
            func `a text body has a type and a transfer encoding header`() throws {
                let headers = try Email.Body.text("Hello").headers

                #expect(headers.map(\.name) == [.contentType, .contentTransferEncoding])
            }

            @Test
            func `a multipart body has a type header only`() throws {
                let body = Email.Body.multipart(try .alternative(textContent: "a", htmlContent: "<p>a</p>"))

                #expect(try body.headers.map(\.name) == [.contentType])
            }
        }
    }
}

extension Email.Body {
    @Suite struct Sent {
        static func email(
            body: Email.Body,
            subject: String = "s",
            additionalHeaders: IETF.RFC.`5322`.Headers = []
        ) throws -> Email {
            try Email(
                to: [try Email.Address("to@example.com")],
                from: try Email.Address("from@example.com"),
                date: .init(secondsSinceEpoch: 0),
                subject: subject,
                body: body,
                additionalHeaders: additionalHeaders
            )
        }

        static func wire(_ body: Email.Body) throws -> String {
            let message = try IETF.RFC.`5322`.Message(from: try Email.Body.Sent.email(body: body))
            return String(decoding: [Byte](message).map(\.bitPattern), as: UTF8.self)
        }

        @Test
        func `a multipart body with 8-bit parts declares 8bit`() throws {
            let body = Email.Body.multipart(try .alternative(textContent: "Grüße", htmlContent: "<p>Grüße</p>"))

            #expect(body.transferEncoding == .eightBit)
            let header = try #require(Email.Body.Sent.wire(body).split(separator: "\r\n\r\n").first)
            #expect(header.contains("Content-Transfer-Encoding: 8bit"))
        }

        @Test(arguments: [
            Email.Body.text("one\ntwo"),
            Email.Body.text("one\rtwo"),
        ])
        func `a bare line break is sent as CRLF`(body: Email.Body) throws {
            #expect(try Email.Body.Sent.wire(body).hasSuffix("\r\n\r\none\r\ntwo"))
        }

        @Test(arguments: [
            Email.Body.text(String(repeating: "a", count: 1200)),
            Email.Body.html(String(repeating: "é", count: 600)),
        ])
        func `a line over 998 bytes is sent quoted-printable`(body: Email.Body) throws {
            let wire = try Email.Body.Sent.wire(body)

            #expect(body.transferEncoding == .quotedPrintable)
            #expect(wire.split(separator: "\r\n").allSatisfy { $0.utf8.count <= 998 })
        }

        @Test
        func `a long line in a multipart body is sent quoted-printable`() throws {
            let body = Email.Body.multipart(
                try .alternative(textContent: String(repeating: "a", count: 1200), htmlContent: "<p>x</p>")
            )
            let wire = try Email.Body.Sent.wire(body)

            #expect(wire.contains("Content-Transfer-Encoding: quoted-printable"))
            #expect(wire.split(separator: "\r\n").allSatisfy { $0.utf8.count <= 998 })
        }

        @Test(arguments: [
            "Content-Type", "content-transfer-encoding", "Subject", "From", "To", "Cc", "Bcc", "Reply-To", "Date",
        ])
        func `a header the email states itself is refused among the additional headers`(name: String) throws {
            let header = try IETF.RFC.`5322`.Header(name: .init(name), value: .init("x"))

            #expect(throws: (any Swift.Error).self) {
                try Email.Body.Sent.email(body: .text("x"), additionalHeaders: [header])
            }
        }
    }
}
