#if JSON
    import Either
    import Email
    import JSON
    import Email_JSON
    import IETF_RFC_6531
    import Testing

    enum `Email Address JSON Tests` {}

    extension `Email Address JSON Tests` {
        @Suite
        struct Test {

            static func text<Value: JSON.Coded>(_ value: Value) throws(JSON.Error) -> String {
                var bytes: [UInt8] = []
                try Value.coder.serialize(value, into: &bytes)
                return String(decoding: bytes, as: UTF8.self)
            }

            static func read<Value: JSON.Coded>(_ text: String, as type: Value.Type = Value.self) throws(JSON.Error) -> Value {
                try Value.coder.parse(text)
            }

            @Test
            func `an address is JSON.Coded, as a value and from a stream`() throws {
                let address = try Email.Address("user@example.com")
                #expect(try Email.Address.serialize(address) == .string("user@example.com"))
                #expect(try Email.Address.deserialize(.string("user@example.com")) == address)
                #expect(try Email.Address?.serialize(nil) == .null)
            }

            @Test
            func `an address has the shape of a string`() {
                #expect(Email.Address.coder.shape == .string)
            }

            @Test
            func `an address is its mailbox text`() throws {
                let address = try Email.Address("user@example.com")
                #expect(try Self.text(address) == "\"user@example.com\"")
                #expect(try Self.read("\"user@example.com\"") == address)
                #expect(try Email.Address(JSON.string("user@example.com")) == address)
            }

            @Test
            func `an address with a display name round-trips through a JSON string`() throws {
                let address = try Email.Address("Jane Doe <jane@example.com>")
                #expect(try Self.read(try Self.text(address)) == address)
            }

            @Test
            func `addresses round-trip inside an array`() throws {
                let addresses = [try Email.Address("a@example.com"), try Email.Address("b@example.org")]
                let coder = JSON.Array(Email.Address.coder)
                var bytes: [UInt8] = []
                try coder.serialize(addresses, into: &bytes)
                #expect(String(decoding: bytes, as: UTF8.self) == #"["a@example.com","b@example.org"]"#)
                #expect(try coder.parse(#"["a@example.com","b@example.org"]"#) == addresses)
            }

            @Test
            func `an invalid address fails with the mailbox error`() throws {
                let expected: IETF.RFC.`6531`.Mailbox.Error
                do throws(IETF.RFC.`6531`.Mailbox.Error) {
                    _ = try Email.Address("not an address")
                    Issue.record("the text should not parse as an address")
                    return
                } catch {
                    expected = error
                }

                #expect(throws: Either<JSON.Error, IETF.RFC.`6531`.Mailbox.Error>.right(expected)) {
                    try Email.Address(JSON.string("not an address"))
                }
            }

            @Test
            func `a value that is not a string fails with the JSON error`() {
                #expect(throws: Either<JSON.Error, IETF.RFC.`6531`.Mailbox.Error>.left(.typeMismatch(expected: "string", got: "number"))) {
                    try Email.Address(JSON.number(42))
                }
            }

            @Test
            func `an invalid address fails reading as a JSON type mismatch`() {
                #expect(throws: JSON.Error.self) {
                    try Self.read("\"not an address\"", as: Email.Address.self)
                }
            }
        }
    }
#endif
