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

            @Test
            func `an address round-trips through a JSON string`() throws {
                let address = try Email.Address("user@example.com")
                #expect(address.json == JSON.string("user@example.com"))
                #expect(address.json.serialize() == "\"user@example.com\"")
                #expect(try Email.Address(jsonString: address.json.serialize()) == address)
                #expect(try Email.Address(address.json) == address)
            }

            @Test
            func `an address with a display name round-trips through a JSON string`() throws {
                let address = try Email.Address("Jane Doe <jane@example.com>")
                #expect(try Email.Address(jsonString: address.json.serialize()) == address)
            }

            @Test
            func `addresses round-trip inside an array`() throws {
                let addresses = [try Email.Address("a@example.com"), try Email.Address("b@example.org")]
                #expect(try [Email.Address](jsonString: addresses.json.serialize()) == addresses)
                #expect(
                    try [Email.Address].from(eventDecodingJsonBytes: addresses.json.serialize().utf8.map(Byte.init(bitPattern:)))
                        == addresses
                )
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
            func `an invalid address fails decoding as a JSON type mismatch`() {
                #expect(throws: JSON.Error.self) {
                    try Email.Address(jsonString: "\"not an address\"")
                }
                #expect(throws: JSON.Error.self) {
                    try Email.Address.from(eventDecodingJsonBytes: "\"not an address\"".utf8.map(Byte.init(bitPattern:)))
                }
            }
        }
    }
#endif
