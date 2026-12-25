#if JSON
    public import Email
    public import Email_Account
    public import JSON

    extension Email.Account {
        @frozen
        public struct Coder {
            @inlinable
            public init() {}
        }
    }

    extension Email.Account.Coder: Hashable {}

    extension Email.Account.Coder: JSON.Coding {
        @inlinable
        public var shape: JSON.Shape { .string }

        @inlinable
        public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Email.Account {
            let text = try JSON.String().parse(&input)
            do throws(Email.Account.Error) {
                return try Email.Account(text)
            } catch {
                throw .typeMismatch(expected: "email account", got: "\"\(text)\" (\(error))")
            }
        }

        @inlinable
        public func serialize(_ output: borrowing Email.Account, into buffer: inout [UInt8]) throws(JSON.Error) {
            try JSON.String().serialize(output.description, into: &buffer)
        }
    }

    extension Email.Account: JSON.Coded {
        @inlinable
        public static var coder: Coder { Coder() }
    }
#endif
