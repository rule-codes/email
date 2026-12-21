import Email
import Email_Sending
import Email_Test_Support
import IETF_RFC_5322
import Testing

enum `Email.Sender Tests` {}

extension `Email.Sender Tests` {

    @Suite
    struct Test {

        @Suite
        struct Unit {}

        @Suite
        struct `Edge Case` {}

        static func letter(_ subject: Swift.String) throws -> Email {
            try Email(
                to: [Email.Address("person@example.com")],
                from: Email.Address("sender@example.com"),
                subject: subject,
                text: "Hello.",
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200)
            )
        }
    }
}

extension `Email.Sender Tests`.Test.Unit {

    @Test(.timeLimit(.minutes(1))) func `the test mailbox records both letters in order`() async throws {
        let mailbox = Email.Mailbox()
        let first = try `Email.Sender Tests`.Test.letter("First")
        let second = try `Email.Sender Tests`.Test.letter("Second")
        try await mailbox.send(first)
        try await mailbox.send(second)
        #expect(mailbox.letters == [first, second])
    }

    @Test(.timeLimit(.minutes(1))) func `a sender is used through the contract`() async throws {
        let mailbox = Email.Mailbox()
        let sender: any Email.Sender = mailbox
        try await sender.send(`Email.Sender Tests`.Test.letter("First"))
        #expect(mailbox.letters.map(\.subject) == ["First"])
    }
}

extension `Email.Sender Tests`.Test.`Edge Case` {

    @Test(.timeLimit(.minutes(1))) func `a failing mailbox throws undelivered and records nothing`() async throws {
        let mailbox = Email.Mailbox(failing: Email.Undelivered("offline"))
        await #expect(throws: Email.Undelivered("offline")) {
            try await mailbox.send(`Email.Sender Tests`.Test.letter("First"))
        }
        #expect(mailbox.letters.isEmpty)
    }
}
