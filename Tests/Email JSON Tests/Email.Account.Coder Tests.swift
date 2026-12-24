#if JSON
    import Email
    import Email_Account
    import Email_JSON
    import JSON
    import Testing

    @Suite struct `Email.Account.Coder Tests` {
        @Test func `an account is its lowercased address as a JSON string, and reads back`() throws {
            let account = try Email.Account("User@Example.com")
            var bytes: [UInt8] = []
            try Email.Account.coder.serialize(account, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == #""user@example.com""#)
            #expect(try Email.Account.coder.parse(#""USER@example.com""#) == account)
            #expect(Email.Account.coder.shape == .string)
        }

        @Test func `a text that is no account, and a value that is no text, fail as a JSON error`() {
            for text in [#""no account""#, #""Jane <jane@example.com>""#, "42"] {
                #expect(throws: JSON.Error.self) { try Email.Account.coder.parse(text) }
            }
        }
    }
#endif
