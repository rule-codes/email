#if EmailReceived
    import Byte
    import Email_Received
    import Email
    import IETF_RFC_2045
    import IETF_RFC_5322
    import Testing

    enum `Email.Received Tests` {}

    extension `Email.Received Tests` {

        @Suite
        struct Test {

            @Suite
            struct Unit {}

            @Suite
            struct `Edge Case` {}

            static func message(_ lines: [String]) -> Email.Received {
                Email.Received([Byte](utf8: lines.joined(separator: "\r\n")))
            }

            static func message(octets: [UInt8]) -> Email.Received {
                Email.Received(octets.map(Byte.init(bitPattern:)))
            }
        }
    }

    extension `Email.Received Tests`.Test.Unit {

        @Test
        func `an encoded subject decodes in its charset`() {
            let message = `Email.Received Tests`.Test.message([
                "Subject: =?ISO-8859-1?Q?Factuur_caf=E9?= =?UTF-8?B?4oKs?=",
                "",
                "x",
            ])

            #expect(message.subject == "Factuur café€")
        }

        @Test
        func `addresses are extracted from a display name`() {
            let message = `Email.Received Tests`.Test.message([
                "From: =?UTF-8?Q?Energie_B=2EV=2E?= <Facturen@Example.NL>",
                "To: a@example.com, \"B\" <b@example.com>",
                "",
                "x",
            ])

            #expect(message.addresses("From") == ["facturen@example.nl"])
            #expect(message.addresses("To") == ["a@example.com", "b@example.com"])
            #expect(message.header("From") == "Energie B.V. <Facturen@Example.NL>")
        }

        @Test
        func `the plain and html bodies decode with their charsets`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: multipart/alternative; boundary=b",
                "",
                "--b",
                "Content-Type: text/plain; charset=iso-8859-1",
                "Content-Transfer-Encoding: quoted-printable",
                "",
                "Bedrag =80 12,50",
                "--b",
                "Content-Type: text/html; charset=utf-8",
                "",
                "<p>Bedrag</p>",
                "--b--",
            ])

            #expect(message.text == "Bedrag € 12,50")
            #expect(message.html == "<p>Bedrag</p>")
            #expect(message.attachments.isEmpty)
        }

        @Test
        func `a pdf attachment keeps its decoded content and RFC 2231 name`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: multipart/mixed; boundary=m",
                "",
                "--m",
                "Content-Type: text/plain",
                "",
                "See attachment",
                "--m",
                "Content-Type: application/pdf",
                "Content-Disposition: attachment; filename*=utf-8''factuur%20oktober.pdf",
                "Content-Transfer-Encoding: base64",
                "",
                "JVBERi0x",
                "--m--",
            ])

            #expect(message.text == "See attachment")
            #expect(message.attachments.count == 1)
            #expect(message.attachments.first?.filename == "factuur oktober.pdf")
            #expect(message.attachments.first?.content == [Byte](utf8: "%PDF-1"))
            #expect(message.attachments.first?.type.subtype.description == "pdf")
        }

        @Test
        func `an encoded word filename and a content type name are read`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: multipart/mixed; boundary=m",
                "",
                "--m",
                "Content-Type: application/pdf",
                "Content-Disposition: attachment; filename=\"=?UTF-8?B?Y2Fmw6kucGRm?=\"",
                "",
                "x",
                "--m",
                "Content-Type: application/pdf; name=\"nota.pdf\"",
                "",
                "y",
                "--m--",
            ])

            #expect(message.attachments.map(\.filename) == ["café.pdf", "nota.pdf"])
        }

        @Test
        func `a forwarded message contributes its body and attachments`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: multipart/mixed; boundary=f",
                "",
                "--f",
                "Content-Type: message/rfc822",
                "",
                "Subject: Inner",
                "Content-Type: multipart/mixed; boundary=i",
                "",
                "--i",
                "Content-Type: text/plain",
                "",
                "Inner text",
                "--i",
                "Content-Type: application/pdf; name=a.pdf",
                "",
                "pdf",
                "--i--",
                "--f--",
            ])

            #expect(message.text == "Inner text")
            #expect(message.attachments.map(\.filename) == ["a.pdf"])
        }
    }

    extension `Email.Received Tests`.Test.`Edge Case` {

        @Test
        func `a raw latin1 header falls back to windows 1252`() {
            let message = `Email.Received Tests`.Test.message(octets: Array("Subject: caf".utf8) + [0xE9] + Array("\r\n\r\nx".utf8))

            #expect(message.subject == "café")
        }

        @Test
        func `raw UTF-8 in a header is kept`() {
            #expect(`Email.Received Tests`.Test.message(["Subject: Rekening – juni", "", "x"]).subject == "Rekening – juni")
        }

        @Test
        func `an unknown charset falls back to the raw octets`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: text/plain; charset=x-unknown",
                "",
                "plain",
            ])

            #expect(message.text == "plain")
        }

        @Test
        func `a message without a body part has no text`() {
            let message = `Email.Received Tests`.Test.message(["Content-Type: image/png", "", "x"])

            #expect(message.text == nil)
            #expect(message.attachments.count == 1)
        }

        @Test
        func `a missing header is absent`() {
            #expect(`Email.Received Tests`.Test.message(["", "x"]).subject == nil)
            #expect(`Email.Received Tests`.Test.message(["", "x"]).addresses("From").isEmpty)
        }
    }

    extension `Email.Received Tests`.Test.`Edge Case` {
        @Test
        func `a UTF-8 subject that holds U+FFFD stays UTF-8`() {
            let message = `Email.Received Tests`.Test.message(["Subject: a\u{FFFD}é", "", "x"])

            #expect(message.subject == "a\u{FFFD}é")
        }

        @Test
        func `internationalized addresses and groups are read`() {
            let message = `Email.Received Tests`.Test.message([
                "To: 用户@example.com, a@example.com",
                "Cc: Team: b@example.com, \"C\" <c@example.com>;, d@example.com",
                "Bcc: undisclosed-recipients:;",
                "",
                "x",
            ])

            #expect(message.addresses("To") == ["用户@example.com", "a@example.com"])
            #expect(message.addresses("Cc") == ["b@example.com", "c@example.com", "d@example.com"])
            #expect(message.addresses("Bcc") == [])
        }

        @Test
        func `a named text part that is neither plain nor HTML is an attachment`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: text/csv; name=a.csv",
                "",
                "1,2",
            ])

            #expect(message.attachments.map(\.filename) == ["a.csv"])
            #expect(message.text == nil)
        }

        @Test
        func `an attachment named in raw UTF-8 is not the letter's text`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: text/plain",
                "Content-Disposition: attachment; filename=\"café.txt\"",
                "",
                "secret",
            ])

            #expect(message.text == nil)
            #expect(message.attachments.map(\.filename) == ["café.txt"])
        }

        @Test
        func `a PDF named in raw UTF-8 stays a PDF`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: application/pdf; name=\"café.pdf\"",
                "",
                "%PDF",
            ])

            #expect(message.text == nil)
            #expect(message.attachments.map(\.filename) == ["café.pdf"])
            #expect(message.attachments.map(\.type.isText) == [false])
        }

        @Test
        func `a malformed parameter does not lose the name beside it`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: application/pdf; foo*=bar; name=ok.pdf",
                "",
                "%PDF",
            ])

            #expect(message.attachments.map(\.filename) == ["ok.pdf"])
        }

        @Test
        func `the text is the first plain part that is no attachment, not the HTML before it`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: multipart/mixed; boundary=m",
                "",
                "--m",
                "Content-Type: text/html",
                "",
                "<p>a</p>",
                "--m",
                "Content-Type: text/plain",
                "Content-Disposition: attachment \t; filename=a.txt",
                "",
                "file",
                "--m",
                "Content-Type: text/plain",
                "",
                "letter",
                "--m--",
            ])

            #expect(message.text == "letter")
            #expect(message.html == "<p>a</p>")
            #expect(message.attachments.map(\.filename) == ["a.txt"])
        }

        @Test
        func `the identifier of a shown part is kept, of an attached or malformed one is not`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: multipart/related; boundary=m",
                "",
                "--m",
                "Content-Type: image/png",
                "Content-ID: <a@example.com>",
                "",
                "x",
                "--m",
                "Content-Type: image/png",
                "Content-Disposition: attachment",
                "Content-ID: <b@example.com>",
                "",
                "x",
                "--m",
                "Content-Type: image/png",
                "Content-ID: none",
                "",
                "x",
                "--m--",
            ])

            #expect(message.attachments.map(\.identifier?.description) == ["<a@example.com>", nil, nil])
        }

        @Test
        func `a disposition that is no token and a name that does not decode are as if absent`() {
            let message = `Email.Received Tests`.Test.message([
                "Content-Type: application/pdf",
                "Content-Disposition: a b; filename*=utf-8''%ZZ",
                "",
                "x",
            ])

            #expect(message.attachments.map(\.filename) == [nil])
        }

        @Test
        func `a named plain text without a disposition is the letter`() {
            let message = `Email.Received Tests`.Test.message(["Content-Type: text/plain; name=a.txt", "", "letter"])

            #expect(message.text == "letter")
            #expect(message.attachments.isEmpty)
        }
    }
#endif
