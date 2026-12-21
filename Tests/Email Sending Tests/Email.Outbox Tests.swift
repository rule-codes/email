#if FileSystem
    import Email_Outbox
    import Email_Sending
    import Email
    import File_System
    import File_System_Test_Support
    import Testing

    extension `Email.Sender Tests`.Test {

        static func names(in folder: File.Directory) throws(File.Directory.Contents.Error) -> [Swift.String] {
            try folder.files().map(\.name.string).sorted()
        }
    }

    extension `Email.Sender Tests`.Test.Unit {

        @Test(.timeLimit(.minutes(1))) func `a letter sent through the outbox appears as one file`() async throws {
            try await File.Directory.temporary { folder in
                let outbox = Email.Outbox(folder: folder.path)
                try await outbox.send(`Email.Sender Tests`.Test.letter("First"))
                #expect(try `Email.Sender Tests`.Test.names(in: folder) == ["Letter.eml"])
                let text = Swift.String(decoding: try File(folder.path / File.Path.Component("Letter.eml")).read.bytes(), as: UTF8.self)
                #expect(text.contains("Subject: First"))
                #expect(text.contains("Hello."))
            }
        }

        @Test(.timeLimit(.minutes(1))) func `two letters sent through the outbox appear as two files`() async throws {
            try await File.Directory.temporary { folder in
                let outbox = Email.Outbox(folder: folder.path)
                try await outbox.send(`Email.Sender Tests`.Test.letter("First"))
                try await outbox.send(`Email.Sender Tests`.Test.letter("Second"))
                #expect(try `Email.Sender Tests`.Test.names(in: folder) == ["Letter 2.eml", "Letter.eml"])
                let first = Swift.String(decoding: try File(folder.path / File.Path.Component("Letter.eml")).read.bytes(), as: UTF8.self)
                let second = Swift.String(decoding: try File(folder.path / File.Path.Component("Letter 2.eml")).read.bytes(), as: UTF8.self)
                #expect(first.contains("Subject: First"))
                #expect(second.contains("Subject: Second"))
            }
        }
    }

    extension `Email.Sender Tests`.Test.`Edge Case` {

        @Test(.timeLimit(.minutes(1))) func `the outbox creates its folder`() async throws {
            try await File.Directory.temporary { folder in
                let inner = try folder.path / File.Path.Component("Outbox") / File.Path.Component("Mail")
                try await Email.Outbox(folder: inner).send(`Email.Sender Tests`.Test.letter("First"))
                #expect(try `Email.Sender Tests`.Test.names(in: File.Directory(inner)) == ["Letter.eml"])
            }
        }

        @Test(.timeLimit(.minutes(1))) func `the outbox does not overwrite a file that is already there`() async throws {
            try await File.Directory.temporary { folder in
                let existing = try folder.path / File.Path.Component("Letter.eml")
                try File(existing).write.atomic("kept")
                try await Email.Outbox(folder: folder.path).send(`Email.Sender Tests`.Test.letter("First"))
                #expect(try `Email.Sender Tests`.Test.names(in: folder) == ["Letter 2.eml", "Letter.eml"])
                #expect(Swift.String(decoding: try File(existing).read.bytes(), as: UTF8.self) == "kept")
            }
        }
    }
#endif
