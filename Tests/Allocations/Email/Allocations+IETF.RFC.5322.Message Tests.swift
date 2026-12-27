#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Email
    import IETF_RFC_5322
    import Testing

    extension Allocations {
        @Test
        func `Message from an email by hand`() throws {
            let address = try Email.Address("a@example.com")
            let email = try Email(
                to: [address],
                from: address,
                date: .init(secondsSinceEpoch: 0),
                subject: "a",
                body: "a",
                additionalHeaders: [.init(name: .keywords, value: try .init("a, b"))]
            )
            Self.record("IETF.RFC.`5322`.Message.init(from:)", expected: 40) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Message(from: email)) } catch {}
            }
        }
    }
#endif
