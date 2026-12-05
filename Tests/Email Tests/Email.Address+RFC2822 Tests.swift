import Domain
import IETF_RFC_2822
import IETF_RFC_6531
import Testing

@testable import Email

enum `EmailAddress+RFC2822 Tests` {}

extension `EmailAddress+RFC2822 Tests` {
    @Suite
    struct `EmailAddress RFC 2822 Tests` {

        @Test
        func `an email address becomes an RFC 2822 address specification`() throws {
            let email = Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("user@example.com"))

            let addrSpec = try IETF.RFC.`2822`.AddrSpec(email)

            #expect(addrSpec.localPart == "user")
            #expect(addrSpec.domain.value == "example.com")
            #expect(addrSpec.description == "user@example.com")
        }

        @Test
        func `an RFC 2822 address specification yields the local part and domain`() throws {
            let email = try Email.Address(IETF.RFC.`2822`.AddrSpec(localPart: "test", domain: .init("example.org")))

            #expect(email.localPart.description == "test")
            #expect(email.domain.name == "example.org")
        }

        @Test
        func `an email address survives an RFC 2822 round trip`() throws {
            let original = Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("hello@world.com"))

            #expect(try Email.Address(IETF.RFC.`2822`.AddrSpec(original)) == original)
        }

        @Test
        func `a subdomain is kept in the RFC 2822 address specification`() throws {
            let email = Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("admin@mail.example.com"))

            let addrSpec = try IETF.RFC.`2822`.AddrSpec(email)

            #expect(addrSpec.localPart == "admin")
            #expect(addrSpec.domain.value == "mail.example.com")
        }

        @Test
        func `a plus-tagged local part is kept in the RFC 2822 address specification`() throws {
            let email = Email.Address(rfc6531: try IETF.RFC.`6531`.Mailbox("user+tag@example.com"))

            let addrSpec = try IETF.RFC.`2822`.AddrSpec(email)

            #expect(addrSpec.localPart == "user+tag")
            #expect(addrSpec.domain.value == "example.com")
        }
    }
}
