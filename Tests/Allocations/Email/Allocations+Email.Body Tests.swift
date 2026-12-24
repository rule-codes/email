#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Email
    import Testing

    extension Allocations {
        static let body: Email.Body = "a"

        @Test
        func `Email Body content type by hand`() {
            Self.record("Email.Body.contentType", expected: 1) { do { Benchmark.consume(try Self.body.contentType) } catch {} }
        }

        @Test
        func `Email Body headers by hand`() {
            Self.record("Email.Body.headers", expected: 6) { do { Benchmark.consume(try Self.body.headers) } catch {} }
        }

        @Test
        func `Email Body string literal by hand`() {
            Self.record("Email.Body.init(stringLiteral:)", expected: 1) { Benchmark.consume(Email.Body(stringLiteral: "a")) }
        }

        @Test
        func `Email Body plain text by hand`() {
            Self.record("Email.Body.text(_:)", expected: 1) { Benchmark.consume(Email.Body.text("a")) }
        }

        @Test
        func `Email Body HTML by hand`() {
            Self.record("Email.Body.html(_:)", expected: 1) { Benchmark.consume(Email.Body.html("a")) }
        }
    }
#endif
