#if EmailReceived
    import Byte
    import Email_Received
    import Email
    import Testing

    extension `Email.Received Tests`.Test.`Edge Case` {
        @Test func `duplicate From headers are ambiguous`() {
            let message = Email.Received([Byte](utf8: "From: bill@allowed.example\r\nFrom: client@other.example\r\n\r\nbody"))
            #expect(message.addresses("From").isEmpty)
        }

        @Test(arguments: [
            (#""local<bill@allowed.example>"@other.example"#, []),
            (#"<"local<bill@allowed.example>"@other.example>"#, []),
            (#""Billing <bill@allowed.example>" <person@other.example>"#, ["person@other.example"]),
            ("Billing (bill@allowed.example) <person@other.example>", ["person@other.example"]),
            ("bill@allowed.example, person@other.example", ["bill@allowed.example", "person@other.example"]),
            ("<bill@allowed.example> trailing", []),
            ("=?UTF-8?Q?=3Cbill=40allowed.example=3E?= <person@other.example>", ["person@other.example"]),
        ])
        func `only syntactic mailbox addresses are returned`(_ header: String, _ expected: [String]) {
            let message = Email.Received([Byte](utf8: "From: \(header)\r\n\r\nbody"))
            #expect(message.addresses("From") == expected)
        }
        @Test func `an escaped parenthesis does not close a comment`() {
            let message = Email.Received([Byte](utf8: "From: person@other.example (a \\) b)\r\n\r\nbody"))
            #expect(message.addresses("From") == ["person@other.example"])
        }
        @Test func `an encoded word that does not decode keeps its text`() {
            let message = Email.Received([Byte](utf8: "Subject: =?UTF-8?B?!!!?=\r\n\r\nbody"))
            #expect(message.subject == "!!!")
        }
        @Test func `a named inline text part is an attachment`() {
            let message = Email.Received([Byte](utf8: "Content-Type: text/plain\r\nContent-Disposition: inline; filename=note.txt\r\n\r\nbody"))
            #expect(message.attachments.map(\.filename) == ["note.txt"])
        }
        @Test func `undecodable attachments remain visible as failures`() {
            let message = Email.Received([Byte](utf8: "Content-Type: application/pdf\r\nContent-Transfer-Encoding: base64\r\n\r\n!invalid!"))
            #expect(message.attachments.isEmpty)
            #expect(message.undecodableAttachmentCount == 1)
        }

    }
#endif
