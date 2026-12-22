import Byte
import IETF_RFC_2045
import IETF_RFC_2046
import Testing

@testable import Email

extension Email.Body {
    @Suite struct Reading {
        @Suite struct Unit {
            @Test
            func `a text body is read as plain, and has no HTML`() {
                let body: Email.Body = .text("Grüße")

                #expect(body.text(of: "plain") == "Grüße")
                #expect(body.text(of: "html") == nil)
            }

            @Test
            func `the alternatives of a multipart body are read by subtype`() throws {
                let body = Email.Body.multipart(try .alternative(textContent: "Grüße", htmlContent: "<p>日本語</p>"))

                #expect(body.text(of: "plain") == "Grüße")
                #expect(body.text(of: "HTML") == "<p>日本語</p>")
            }

            @Test
            func `a mixed multipart body is not read as text`() throws {
                let body = Email.Body.multipart(try .mixed(parts: [.init(contentType: .textPlainUTF8, text: "Hello")]))

                #expect(body.text(of: "plain") == nil)
            }

            @Test
            func `an HTML body is read as HTML`() {
                let body: Email.Body = .html("<p>Grüße</p>")

                #expect(body.text(of: "html") == "<p>Grüße</p>")
            }

            @Test
            func `a US-ASCII body is read`() {
                let body: Email.Body = .text([Byte](utf8: "Hello"), charset: .usASCII)

                #expect(body.text(of: "plain") == "Hello")
            }

            @Test
            func `an alternative without a charset is read as US-ASCII`() throws {
                let part = IETF.RFC.`2046`.BodyPart(
                    contentType: try .init(type: "text", subtype: "plain"),
                    text: "Hello"
                )
                let boundary = try IETF.RFC.`2046`.Multipart.mixed(parts: [part]).boundary
                let body = Email.Body.multipart(
                    try .init(subtype: .alternative, parts: [part], boundary: boundary)
                )

                #expect(body.text(of: "plain") == "Hello")
            }
        }
    }
}

extension Email.Body.Reading.Unit {
    @Test
    func `the text of a part is read whatever its transfer encoding, and without a content type`() throws {
        let encoded = IETF.RFC.`2046`.BodyPart(
            headers: .init(contentType: .textPlainUTF8, contentTransferEncoding: .base64),
            content: .init("Grüße")
        )
        let untyped = IETF.RFC.`2046`.BodyPart(headers: .init(), content: .init("Hello"))

        #expect(Email.Body.multipart(try .init(subtype: .alternative, parts: [encoded], boundary: try .init("b"))).text(of: "plain") == "Grüße")
        #expect(Email.Body.multipart(try .init(subtype: .alternative, parts: [untyped], boundary: try .init("b"))).text(of: "plain") == "Hello")
    }
}
