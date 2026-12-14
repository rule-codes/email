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
        }
    }
}
