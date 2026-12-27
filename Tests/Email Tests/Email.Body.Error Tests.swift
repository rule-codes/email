import IETF_RFC_2045
import IETF_RFC_2046
import IETF_RFC_2387
import IETF_RFC_5322
import Testing

@testable import Email

@Suite
struct `Email.Body.Error Tests` {

    @Test
    func `each error says what the letter lacks`() throws {
        let id = try IETF.RFC.`5322`.Message.ID("<logo@example.com>")
        let csv = try IETF.RFC.`2045`.ContentType(type: "text", subtype: "csv")
        let message = try IETF.RFC.`2045`.ContentType(type: "message", subtype: "rfc822")

        #expect(
            [Email.Body.Error.empty, .shownWithoutHTML(id), .repeatedIdentifier(id), .unnamedText(csv), .composite(message)]
                .map(\.description) == [
                    "A letter has text, HTML or both",
                    "The attachment <logo@example.com> is shown in the letter, which has no HTML to show it",
                    "Two attachments are named <logo@example.com>",
                    "A shown text/csv attachment needs a name, else it reads as the letter's text",
                    "A message/rfc822 entity cannot be an attachment",
                ]
        )
    }

    @Test
    func `an error from a standard below carries its own words`() {
        let header = IETF.RFC.`5322`.Header.Value.Error.nonASCII("é")

        #expect(Email.Body.Error.header(header).description == "Failed to write a part header: \(header)")
        #expect(
            Email.Body.Error.multipart(.emptyParts).description
                == "Failed to construct multipart body: Multipart message must contain at least one body part"
        )
        #expect(
            Email.Body.Error.related(.emptyParts).description
                == "Failed to relate the shown attachments to the HTML: Multipart/related must have at least one body part"
        )
    }
}
