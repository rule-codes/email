public import Email

extension Email {

    public protocol Sender: Sendable {

        func send(_ letter: Email) async throws(Email.Undelivered)
    }
}
