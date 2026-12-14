#if Form
    import Email
    import Email_Form
    import Form
    import Testing

    enum `Email Address Form Tests` {}

    extension `Email Address Form Tests` {
        @Suite
        struct Test {
            static var record: Form.Record<Email.Address.Fields, Form.Repeated<Email.Address.Fields>> {
                Form.Record(
                    Form.Member("address", Email.Address.fields),
                    Form.Member("cc", Form.Repeated(Email.Address.fields), absent: [])
                )
            }

            @Test
            func `an address is its mailbox text in a form`() throws {
                let address = try Email.Address("user+tag@example.com")
                #expect(try Self.record.text((address, [])) == "address=user%2Btag%40example.com")
                #expect(try Self.record.parse([Form.Pair("address", "user+tag@example.com")]).0 == address)
            }

            @Test
            func `an address given more than once reads as each address`() throws {
                let read = try Self.record.parse([
                    Form.Pair("address", "a@example.com"), Form.Pair("cc", "b@example.com"), Form.Pair("cc", "Jane <c@example.com>"),
                ])
                #expect(read.1 == [try Email.Address("b@example.com"), try Email.Address("Jane <c@example.com>")])
            }

            @Test
            func `a text that is no address is refused`() {
                #expect(throws: Form.Error.invalid(path: ["address"], value: "nobody", expected: "email address")) {
                    try Self.record.parse([Form.Pair("address", "nobody")])
                }
            }
        }
    }
#endif
