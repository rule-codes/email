#if JSON
    public import Either
    public import Email
    public import JSON
    public import IETF_RFC_6531

    extension Email.Address {

        @inlinable
        public init(
            _ json: JSON
        ) throws(Either<JSON.Error, IETF.RFC.`6531`.Mailbox.Error>) {
            let text: String
            do throws(JSON.Error) {
                text = try JSON.String().parse(json.serialize())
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

    extension Email.Address {
        @frozen
        public struct Coder: Sendable {
            @inlinable
            public init() {}
        }
    }

    extension Email.Address.Coder: JSON.Coding {
        @inlinable
        public var shape: JSON.Shape { .string }

        @inlinable
        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Email.Address {
            let text = try JSON.String().parse(&input)
            do throws(IETF.RFC.`6531`.Mailbox.Error) {
                return try Email.Address(text)
            } catch {
                throw .typeMismatch(expected: "email address", got: "\"\(text)\" (\(error))")
            }
        }

        @inlinable
        public func serialize(_ output: borrowing Email.Address, into buffer: inout [UInt8]) throws(JSON.Error) {
            try JSON.String().serialize(output.rfc6531.description, into: &buffer)
        }
    }

    extension Email.Address: JSON.Coded {
        @inlinable
        public static var coder: Coder { Coder() }
    }

    extension Email.Address: JSON.Serializable {
        @inlinable
        public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> Self {
            try Self.coder.parse(&events)
        }
    }
#endif
