public import Email_Sending
import Synchronization

extension Email {

    public final class Mailbox: Email.Sender {

        private let state = Mutex<[Email]>([])

        public let failure: Email.Undelivered?

        public init(failing failure: Email.Undelivered? = nil) {
            self.failure = failure
        }

        public var letters: [Email] {
            state.withLock { $0 }
        }

        public func send(_ letter: Email) async throws(Email.Undelivered) {
            if let failure { throw failure }
            state.withLock { $0.append(letter) }
        }
    }
}
