#if Form
    public import Coder
    public import Email
    public import Form

    extension Email.Address: Form.Coded {

        @inlinable
        public static var fields: Map<String, Email.Address, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>()
                .map(
                    to: { text throws(Form.Error) in
                        do {
                            return try Email.Address(text)
                        } catch {
                            throw .invalid(path: [], value: text, expected: "email address")
                        }
                    },
                    from: { $0.description }
                )
        }
    }
#endif
