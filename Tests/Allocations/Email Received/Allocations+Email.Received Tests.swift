#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Email
    import Email_Received
    import Testing

    extension Allocations {
        @Test
        func `Email Received addresses of a list by hand`() {
            let received = Email.Received(
                [Byte](utf8: "To: \"Doe, Jane\" <jane.doe@example.com>, John (work) <john@example.org>, plain@example.net\r\n\r\nx")
            )
            Self.record("Email.Received.addresses(_:)", expected: 27) { Benchmark.consume(received.addresses("To")) }
        }
    }
#endif
