#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Email
    import IETF_RFC_2822
    import Testing

    extension Allocations {
        @Test
        func `Email Address from an addr-spec keeps the domain's labels by hand`() throws {
            let domain = try IETF.RFC.`2822`.AddrSpec.Domain("a")
            let addrSpec = try IETF.RFC.`2822`.AddrSpec(localPart: "a", domain: domain)
            Self.record("Email.Address.init(_: IETF.RFC.`2822`.AddrSpec)", expected: 1) {
                do { Benchmark.consume(try Email.Address(addrSpec)) } catch {}
            }
        }
    }
#endif
