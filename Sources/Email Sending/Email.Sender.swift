public import Email_Standard

extension Email {

    /// Sends a letter. A sender either hands the letter on, or throws ``Email/Undelivered`` and the letter is not sent.
    public protocol Sender: Sendable {

        func send(_ letter: Email) async throws(Email.Undelivered)
    }
}
