import Email
import Email_Account
import Testing

enum `Email.Account Tests` {}

extension `Email.Account Tests` {

    @Suite
    struct Test {

        @Suite
        struct Unit {}

        @Suite
        struct `Edge Case` {}
    }
}

extension `Email.Account Tests`.Test.Unit {

    @Test func `the whole address is lowercased`() throws {
        let account = try Email.Account("Coen.TEN@Example.COM")
        #expect(account.description == "coen.ten@example.com")
        #expect(account.address.address == "coen.ten@example.com")
    }

    @Test func `two spellings that differ in case are the same account`() throws {
        #expect(try Email.Account("Person@Example.com") == Email.Account("person@example.COM"))
    }

    @Test func `an address of 254 bytes is an account`() throws {
        let address = String(repeating: "a", count: 64) + "@" + Self.domain(length: 254 - 65)
        #expect(address.utf8.count == 254)
        #expect(try Email.Account(address).description == address)
    }

    @Test func `an address of 255 bytes is too long`() {
        let address = String(repeating: "a", count: 64) + "@" + Self.domain(length: 255 - 65)
        #expect(throws: Email.Account.Error.length(255)) { try Email.Account(address) }
    }

    @Test(arguments: ["a b@example.com", "a\tb@example.com", "ab@example.com\n", "a\u{0}b@example.com", "a\u{7F}b@example.com", " ab@example.com"])
    func `a control byte or a space is refused`(_ address: String) {
        #expect(throws: Email.Account.Error.byte) { try Email.Account(address) }
    }

    @Test(arguments: ["Person<person@example.com>", "\"Person\"<person@example.com>", "<person@example.com>"])
    func `a display name is refused`(_ address: String) {
        #expect(throws: Email.Account.Error.displayName) { try Email.Account(address) }
    }

    @Test(arguments: ["", "person", "@example.com", "person@", "person@@example.com"])
    func `an invalid address is refused`(_ address: String) {
        #expect {
            try Email.Account(address)
        } throws: { error in
            guard case .address = error as? Email.Account.Error else { return false }
            return true
        }
    }

    static func domain(length: Int) -> String {
        var labels: [String] = []
        var remaining = length
        while remaining > 0 {
            let label = min(63, remaining)
            labels.append(String(repeating: "b", count: label))
            remaining -= label + 1
        }
        let domain = labels.joined(separator: ".")
        return String(domain.prefix(length - 4)) + ".com"
    }
}

extension `Email.Account Tests`.Test.`Edge Case` {

    @Test func `lowercasing runs before the length check`() throws {
        let address = "A" + String(repeating: "a", count: 63) + "@" + `Email.Account Tests`.Test.Unit.domain(length: 254 - 65)
        #expect(try Email.Account(address).description == address.lowercased())
    }
}

extension `Email.Account Tests`.Test.`Edge Case` {
    @Test
    func `a Unicode domain is an account, the same as its ASCII form`() throws {
        let account = try Email.Account("a@münchen.de")

        #expect(account.description == "a@xn--mnchen-3ya.de")
        #expect(try account == Email.Account("a@xn--mnchen-3ya.de"))
    }

    @Test(arguments: ["<a@münchen.de>", "<a@b.com>", "n<a@b.com>"])
    func `angle brackets are still refused`(text: String) {
        #expect(throws: Email.Account.Error.displayName) { try Email.Account(text) }
    }
}
