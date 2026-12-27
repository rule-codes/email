import IETF_RFC_1123
import IETF_RFC_2822
import IETF_RFC_5321
import IETF_RFC_5322
import IETF_RFC_6531
import Testing

@testable import Email

@Suite
struct `Interchange Tests` {

    @Test
    func `an RFC 5321 email address survives a round trip through an email address`() throws {
        let original = try IETF.RFC.`5321`.EmailAddress("user@example.com")

        let converted = try #require(try Email.Address(rfc5321: original).rfc5321)

        #expect(converted == original)
        #expect(converted.address == original.address)
        #expect(converted.displayName == original.displayName)
        #expect(converted.localPart.description == original.localPart.description)
        #expect(converted.domain.name == original.domain.name)
    }

    @Test
    func `an RFC 5322 mailbox survives a round trip through an email address`() throws {
        let original = try IETF.RFC.`5322`.Mailbox("John Doe <john@example.com>")

        let converted = try #require(try Email.Address(rfc5322: original).rfc5322)

        #expect(converted.address == original.address)
        #expect(converted.displayName == original.displayName)
        #expect(converted.displayName == "John Doe")
    }

    @Test
    func `an RFC 6531 mailbox survives a round trip through an email address`() throws {
        let original = try IETF.RFC.`6531`.Mailbox("用户@example.com")

        let converted = Email.Address(rfc6531: original).rfc6531

        #expect(converted == original)
        #expect(converted.address == original.address)
        #expect(converted.displayName == original.displayName)
        #expect(IETF.RFC.`6531`.Mailbox(Email.Address(rfc6531: original)) == original)
    }

    @Test
    func `an ASCII email address has the same address in every RFC form`() throws {
        let email = Email.Address(
            localPart: try IETF.RFC.`6531`.Mailbox.LocalPart("test"),
            domain: try IETF.RFC.`1123`.Domain("example.com")
        )

        #expect(email.rfc5321?.address == "test@example.com")
        #expect(email.rfc5322?.address == "test@example.com")
        #expect(email.rfc6531.address == "test@example.com")
    }

    @Test
    func `an internationalized RFC 6531 mailbox keeps only its RFC 6531 form`() throws {
        let email = Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("用户@example.com"))

        #expect(email.isInternationalized)
        #expect(email.rfc5321 == nil)
        #expect(email.rfc5322 == nil)
        #expect(email.rfc6531.address == "用户@example.com")
    }

    @Test
    func `a display name that holds an angle address is read back as a name`() throws {
        let written = Email.Address(
            displayName: "x <y@z.com>",
            localPart: try .init("a"),
            domain: try .init("b.com")
        )

        let read = try Email.Address(written.description)

        #expect(read.address == "a@b.com")
        #expect(read.displayName == "x <y@z.com>")
        #expect(written.rfc5322.map(\.description) == written.description)
        #expect(try written.rfc5322.map { try IETF.RFC.`5322`.Mailbox($0.description).address } == "a@b.com")
    }
}

extension `Interchange Tests` {

    @Test
    func `an address of another standard that RFC 6531 does not hold is refused`() throws {
        let empty = try IETF.RFC.`5321`.EmailAddress(localPart: .init("\"\""), domain: .init("example.com"))
        let long = try IETF.RFC.`5322`.Mailbox(
            localPart: .init(String(repeating: "a", count: 65)),
            domain: IETF.RFC.`1123`.Domain("example.com")
        )
        let literal = try IETF.RFC.`2822`.AddrSpec(localPart: "a", domain: .init("[192.0.2.1]"))

        #expect(throws: Email.Address.Error.rfc6531(.invalidLocalPart(.invalidQuotedString("\"\"")))) {
            try Email.Address(rfc5321: empty)
        }
        #expect(throws: Email.Address.Error.rfc6531(.invalidLocalPart(.tooLong(65)))) {
            try Email.Address(rfc5322: long)
        }
        #expect {
            try Email.Address(literal)
        } throws: { error in
            guard case .rfc6531(.invalidDomain) = error as? Email.Address.Error else { return false }
            return true
        }
    }
}
