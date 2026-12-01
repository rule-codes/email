public import Email_Sending
import Synchronization

extension Email {

    /// A sender for tests that records each letter it is sent, in order.
    ///
    /// A mailbox made with a failure records nothing, and throws that failure for every letter.
    public final class Mailbox: Email.Sender {

        private let state = Mutex<[Email]>([])

        /// The failure every send throws, if any.
        public let failure: Email.Undelivered?

        public init(failing failure: Email.Undelivered? = nil) {
            self.failure = failure
        }

        /// The letters sent so far, oldest first.
        public var letters: [Email] {
            state.withLock { $0 }
        }

        public func send(_ letter: Email) async throws(Email.Undelivered) {
            if let failure { throw failure }
            state.withLock { $0.append(letter) }
        }
    }
}
