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
            ("a@x.example (one (two) three)", ["a@x.example"]),
            (#""A \" <b@x.example>" <a@x.example>"#, ["a@x.example"]),
            (#""a>b"@x.example"#, []),
            ("  < a@x.example >  ", ["a@x.example"]),
            ("Team: a@x.example,, <b@x.example> ;", ["a@x.example", "b@x.example"]),
            ("Team: a@x.example;, b@x.example", ["a@x.example", "b@x.example"]),
            ("Team: a@x.example; ", ["a@x.example"]),
            ("A@MÜNCHEN.example", ["a@münchen.example"]),
            (#""a, b"@x.example"#, [#""a, b"@x.example"#]),
        ])
        func `only syntactic mailbox addresses are returned`(_ header: String, _ expected: [String]) {
            let message = Email.Received([Byte](utf8: "From: \(header)\r\n\r\nbody"))
            #expect(message.addresses("From") == expected)
        }
        @Test(arguments: [
            "a@x.example,, b@x.example",
            "a@x.example,",
            "<<a@x.example>>",
            "<a@x.example> <b@x.example>",
            "a@x.example>",
            "<a@x.example",
            "<>",
            "a@x.example (one",
            #""a@x.example"#,
            "a@x.example;",
            "Team: a@x.example",
            "Team: Inner: a@x.example;;",
            ": a@x.example;",
            "<b@x.example>: a@x.example;",
            "Team: nobody;",
            "Team: <>;",
            "Team: a@x.example; b@x.example",
            "Team: a@x.example; <b@x.example>",
            "Team: a@x.example; b@x.example, c@x.example",
            "Team: a@x.example; Other: b@x.example;",
        ])
        func `a list that breaks the grammar names nobody`(_ header: String) {
            let message = Email.Received([Byte](utf8: "From: \(header)\r\n\r\nbody"))
            #expect(message.addresses("From") == [])
        }
        @Test func `a header is found whatever its case, and another header does not count`() {
            let message = Email.Received([Byte](utf8: "FROM: a@x.example\r\nTo: b@x.example\r\n\r\nbody"))
            #expect(message.addresses("from") == ["a@x.example"])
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
