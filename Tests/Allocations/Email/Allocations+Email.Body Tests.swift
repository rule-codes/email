#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Email
    import Testing

    extension Allocations {
        static let body: Email.Body = "a"

        @Test
        func `Email Body content type by hand`() {
            Self.record("Email.Body.contentType", expected: 1) { Benchmark.consume(try Self.body.contentType) }
        }

        @Test
        func `Email Body headers by hand`() {
            Self.record("Email.Body.headers", expected: 6) { Benchmark.consume(try Self.body.headers) }
        }

        @Test
        func `Email Body string literal by hand`() {
            Self.record("Email.Body.init(stringLiteral:)", expected: 1) { Benchmark.consume(Email.Body(stringLiteral: "a")) }
        }
    }
#endif
