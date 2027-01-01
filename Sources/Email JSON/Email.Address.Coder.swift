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
                text = try JSON.String().parse(json: json)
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
        public struct Coder {
            @inlinable
            public init() {}
        }
    }

    extension Email.Address.Coder: JSON.Coding {
        public typealias Input = JSON.Span.Stream
        public typealias Output = Email.Address
        public typealias Failure = JSON.Error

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
        public func serialize(_ output: borrowing Email.Address, into buffer: inout Buffer) throws(JSON.Error) {
            try JSON.String().serialize(output.rfc6531.description, into: &buffer)
        }
    }

    extension Email.Address: JSON.Coded {
        @inlinable
        public static var coder: Coder { Coder() }
    }

    extension Email.Address.Coder: Swift.Hashable {}
#endif
