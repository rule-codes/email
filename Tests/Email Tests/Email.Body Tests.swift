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
