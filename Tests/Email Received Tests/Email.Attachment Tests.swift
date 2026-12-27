#if EmailReceived
    import Binary
    import Byte
    import Email_Received
    import Email
    import IETF_RFC_1123
    import IETF_RFC_2045
    import IETF_RFC_5322
    import Testing

    enum `Email.Attachment Tests` {}

    extension `Email.Attachment Tests` {

        @Suite
        struct Test {

            @Suite
            struct Unit {}

            @Suite
            struct `Edge Case` {}

            static let text = "Beste,\r\nde factuur zit erbij — €12."

            static let html = "<p>Zie <img src=\"cid:logo@example.com\"> €12</p>"

            static func attachment(
                _ filename: String?,
                type: String = "application",
                subtype: String = "pdf",
                octets: Int = 200,
                identifier: IETF.RFC.`5322`.Message.ID? = nil
            ) throws -> Email.Attachment {
                Email.Attachment(
                    filename: filename.map { Email.Attachment.Filename($0) },
                    type: try IETF.RFC.`2045`.ContentType(type: type, subtype: subtype),
                    content: (0..<octets).map { Byte(bitPattern: UInt8(truncatingIfNeeded: $0)) },
                    identifier: identifier
                )
            }

            static func logo() throws -> Email.Attachment {
                try attachment(
                    "logo.png",
                    type: "image",
                    subtype: "png",
                    identifier: try IETF.RFC.`5322`.Message.ID("<logo@example.com>")
                )
            }

            static func wire(_ body: Email.Body) throws -> [Byte] {
                let email = try Email(
                    to: [try Email.Address("to@example.com")],
                    from: try Email.Address("from@example.com"),
                    date: .init(secondsSinceEpoch: 0),
                    subject: "Factuur",
                    body: body
                )
                return [Byte](try IETF.RFC.`5322`.Message(from: email))
            }

            static func read(_ body: Email.Body) throws -> Email.Received {
                Email.Received(try wire(body))
            }
        }
    }

    extension `Email.Attachment Tests`.Test.Unit {

        @Test(arguments: [1, 3])
        func `text with attachments reads back`(count: Int) throws {
            let attachments = try (0..<count).map { try `Email.Attachment Tests`.Test.attachment("\($0).pdf") }
            let body = try Email.Body(text: `Email.Attachment Tests`.Test.text, attachments: attachments)
            let received = try `Email.Attachment Tests`.Test.read(body)

            #expect(received.text == `Email.Attachment Tests`.Test.text)
            #expect(received.html == nil)
            #expect(received.attachments == attachments)
        }

        @Test(arguments: [1, 3])
        func `HTML with attachments reads back`(count: Int) throws {
            let attachments = try (0..<count).map { try `Email.Attachment Tests`.Test.attachment("\($0).pdf") }
            let body = try Email.Body(html: "<p>a</p>", attachments: attachments)
            let received = try `Email.Attachment Tests`.Test.read(body)

            #expect(received.text == nil)
            #expect(received.html == "<p>a</p>")
            #expect(received.attachments == attachments)
        }

        @Test(arguments: [0, 1, 3])
        func `text and HTML with attachments read back`(count: Int) throws {
            let attachments = try (0..<count).map { try `Email.Attachment Tests`.Test.attachment("\($0).pdf") }
            let body = try Email.Body(text: "a", html: "<p>a</p>", attachments: attachments)
            let received = try `Email.Attachment Tests`.Test.read(body)

            #expect(received.text == "a")
            #expect(received.html == "<p>a</p>")
            #expect(received.attachments == attachments)
        }

        @Test
        func `a shown attachment stands beside one that is not`() throws {
            let logo = try `Email.Attachment Tests`.Test.logo()
            let invoice = try `Email.Attachment Tests`.Test.attachment("factuur.pdf")
            let body = try Email.Body(
                text: `Email.Attachment Tests`.Test.text,
                html: `Email.Attachment Tests`.Test.html,
                attachments: [logo, invoice]
            )
            let received = try `Email.Attachment Tests`.Test.read(body)
            let wire = String(decoding: try `Email.Attachment Tests`.Test.wire(body).map(\.bitPattern), as: UTF8.self)

            #expect(received.text == `Email.Attachment Tests`.Test.text)
            #expect(received.html == `Email.Attachment Tests`.Test.html)
            #expect(received.attachments == [logo, invoice])
            #expect(
                wire.split(separator: "\r\n").compactMap { line in
                    ["mixed", "alternative", "related"].first { line.contains("Content-Type: multipart/\($0)") }
                } == ["mixed", "alternative", "related"]
            )
            #expect(wire.contains("Content-ID: <logo@example.com>"))
            #expect(wire.split(separator: "\r\n").allSatisfy { $0.utf8.count <= 998 })
        }

        @Test
        func `a shown attachment with HTML only is related to it`() throws {
            let logo = try `Email.Attachment Tests`.Test.logo()
            let body = try Email.Body(html: `Email.Attachment Tests`.Test.html, attachments: [logo])
            let received = try `Email.Attachment Tests`.Test.read(body)

            #expect(try body.contentType.subtype.description == "related")
            #expect(received.html == `Email.Attachment Tests`.Test.html)
            #expect(received.attachments == [logo])
        }

        @Test(arguments: [
            "plain.pdf",
            "a \"quoted\" name.pdf",
            "name with  spaces.pdf",
            "a/b..c\\d.pdf",
            "café — 100%.pdf",
            "Счёт 請求書 فاتورة.pdf",
            "=?utf-8?q?x?=.pdf",
            String(repeating: "lang ", count: 30) + ".pdf",
            String(repeating: "請求書", count: 80) + ".pdf",
        ])
        func `a name reads back as it was given`(filename: String) throws {
            let attachment = try `Email.Attachment Tests`.Test.attachment(filename)
            let body = try Email.Body(text: "a", attachments: [attachment])
            let wire = try `Email.Attachment Tests`.Test.wire(body)

            #expect(Email.Received(wire).attachments == [attachment])
            #expect(wire.allSatisfy { $0.bitPattern < 0x80 })
            #expect(
                String(decoding: wire.map(\.bitPattern), as: UTF8.self)
                    .split(separator: "\r\n")
                    .allSatisfy { $0.utf8.count <= 998 }
            )
        }
    }

    extension `Email.Attachment Tests`.Test.`Edge Case` {

        @Test
        func `a filename keeps the text it was given`() {
            let name: Email.Attachment.Filename = "../café.pdf"

            #expect(name == Email.Attachment.Filename("../café.pdf"))
            #expect(name.description == "../café.pdf")
        }

        @Test
        func `a letter without text and HTML is refused`() {
            #expect(throws: Email.Body.Error.empty) {
                try Email.Body(attachments: [])
            }
        }

        @Test
        func `a shown attachment without HTML is refused`() throws {
            let logo = try `Email.Attachment Tests`.Test.logo()

            #expect(throws: Email.Body.Error.self) {
                try Email.Body(text: "a", attachments: [logo])
            }
        }

        @Test
        func `two attachments with one identifier are refused`() throws {
            let logo = try `Email.Attachment Tests`.Test.logo()

            #expect(throws: Email.Body.Error.self) {
                try Email.Body(html: "<p></p>", attachments: [logo, logo])
            }
        }

        @Test
        func `a shown text without a name is refused, and one with a name is not`() throws {
            let id = try IETF.RFC.`5322`.Message.ID("<note@example.com>")
            let unnamed = try `Email.Attachment Tests`.Test.attachment(nil, type: "text", subtype: "plain", identifier: id)
            let named = try `Email.Attachment Tests`.Test.attachment("a.txt", type: "text", subtype: "csv", identifier: id)

            #expect(throws: Email.Body.Error.unnamedText(unnamed.type)) {
                try Email.Body(html: "<p></p>", attachments: [unnamed])
            }
            #expect(try `Email.Attachment Tests`.Test.read(try Email.Body(html: "<p></p>", attachments: [named])).attachments == [named])
        }

        @Test
        func `an attachment without a name reads back without one`() throws {
            let attachment = try `Email.Attachment Tests`.Test.attachment(nil)

            #expect(try `Email.Attachment Tests`.Test.read(try Email.Body(text: "a", attachments: [attachment])).attachments == [attachment])
        }

        @Test
        func `an attachment of several parts is refused`() throws {
            let several = try `Email.Attachment Tests`.Test.attachment("a", type: "multipart", subtype: "mixed")

            #expect(throws: Email.Body.Error.composite(several.type)) {
                try Email.Body(text: "a", attachments: [several])
            }
        }

        @Test(arguments: [
            (String(repeating: "a", count: 56) + ".pdf", "filename="),
            (String(repeating: "a", count: 57) + ".pdf", "filename*"),
            ("why?.pdf", "filename="),
            ("a=?.pdf", "filename*"),
        ])
        func `a name of up to 60 bytes that reads as no encoded word is written as it is`(name: String, field: String) throws {
            let attachment = try `Email.Attachment Tests`.Test.attachment(name)
            let wire = try `Email.Attachment Tests`.Test.wire(try Email.Body(text: "a", attachments: [attachment]))

            #expect(String(decoding: wire.map(\.bitPattern), as: UTF8.self).contains(field))
            #expect(Email.Received(wire).attachments == [attachment])
        }

        @Test
        func `a message cannot be an attachment`() throws {
            let message = try `Email.Attachment Tests`.Test.attachment("a.eml", type: "message", subtype: "rfc822")

            #expect(throws: Email.Body.Error.composite(message.type)) {
                try Email.Body(text: "a", attachments: [message])
            }
        }
    }
#endif
