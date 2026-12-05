#if JSON
    public import Either
    public import Email
    public import JSON
    public import IETF_RFC_6531

    extension Email.Address {

        /// The address a JSON string spells. A value that is not a string fails with the JSON error,
        /// and a string that is not an RFC 6531 mailbox fails with the mailbox's own error.
        @inlinable
        public init(
            _ json: JSON
        ) throws(Either<JSON.Error, IETF.RFC.`6531`.Mailbox.Error>) {
            let text: String
            do throws(JSON.Error) {
                text = try String.deserialize(json)
            } catch {
                throw .left(error)
            }
            do throws(IETF.RFC.`6531`.Mailbox.Error) {
                try self.init(text)
            } catch {
                throw .right(error)
            }
        }
    }

    extension Email.Address: JSON.Serializable {

        @inlinable
        public static func serialize(_ value: Email.Address) -> JSON {
            .string(value.rfc6531.description)
        }

        @inlinable
        public static func deserialize(_ json: JSON) throws(JSON.Error) -> Email.Address {
            try validated(try String.deserialize(json))
        }

        @inlinable
        public static func deserialize(
            events: inout JSON.Span.Stream
        ) throws(JSON.Error) -> Email.Address {
            try validated(try String.deserialize(events: &events))
        }

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> Email.Address {
            do throws(IETF.RFC.`6531`.Mailbox.Error) {
                return try Email.Address(text)
            } catch {
                throw .typeMismatch(expected: "email address", got: "\"\(text)\" (\(error))")
            }
        }
    }
#endif
