import Foundation
import RFC_1123
import RFC_6531
import Testing

@testable import Email
import Email_Foundation_Integration

@Suite
struct `EmailAddress Foundation Integration Tests` {

    @Test
    func `an email address round-trips through JSON`() throws {
        let email = Email.Address(
            displayName: "John Doe",
            localPart: try IETF.RFC.`6531`.Mailbox.LocalPart("john.doe"),
            domain: try IETF.RFC.`1123`.Domain("example.com")
        )

        let data = try JSONEncoder().encode(email)

        #expect(try JSONDecoder().decode(Email.Address.self, from: data) == email)
    }

    @Test
    func `an email address encodes as its mailbox text`() throws {
        let email = Email.Address(
            localPart: try IETF.RFC.`6531`.Mailbox.LocalPart("user"),
            domain: try IETF.RFC.`1123`.Domain("example.com")
        )

        let data = try JSONEncoder().encode(email)

        #expect(String(decoding: data, as: UTF8.self) == #""user@example.com""#)
        #expect(try JSONDecoder().decode(Email.Address.self, from: data) == email)
    }

    @Test
    func `a display name is kept in the mailbox text`() throws {
        let data = Data(#""John Doe <john.doe@example.com>""#.utf8)

        let email = try JSONDecoder().decode(Email.Address.self, from: data)

        #expect(email.displayName == "John Doe")
        #expect(email.address == "john.doe@example.com")
        #expect(try JSONEncoder().encode(email) == data)
    }
}
