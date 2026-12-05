public import Domain
public import IETF_RFC_1123
public import IETF_RFC_2822
public import IETF_RFC_5321
public import IETF_RFC_5322
public import IETF_RFC_6531
import IETF_RFC_6531_RFC_2822

extension Email {

    public struct Address: Hashable, Sendable {

        private let canonical: IETF.RFC.`6531`.Mailbox

        internal init(canonical: IETF.RFC.`6531`.Mailbox) {
            self.canonical = canonical
        }

        public init(
            displayName: String? = nil,
            localPart: IETF.RFC.`6531`.Mailbox.LocalPart,
            domain: IETF.RFC.`1123`.Domain
        ) {
            self.canonical = IETF.RFC.`6531`.Mailbox(
                displayName: displayName,
                localPart: localPart,
                domain: domain
            )
        }
    }
}

extension Email.Address {

    public var name: String? { displayName }

    public var displayName: String? { canonical.displayName }

    public var localPart: IETF.RFC.`6531`.Mailbox.LocalPart { canonical.localPart }

    public var domain: Domain {
        Domain(rfc1123: canonical.domain)
    }

    public var address: String { canonical.address }

    public var isASCII: Bool { canonical.isASCII }

    public var isInternationalized: Bool { !isASCII }
}

extension Email.Address {

    public var rfc6531: IETF.RFC.`6531`.Mailbox { canonical }

    public var rfc5321: IETF.RFC.`5321`.EmailAddress? {
        do throws(IETF.RFC.`6531`.Mailbox.ConversionError) {
            return try IETF.RFC.`5321`.EmailAddress(canonical)
        } catch {
            return nil
        }
    }

    public var rfc5322: IETF.RFC.`5322`.Mailbox? {
        do throws(IETF.RFC.`6531`.Mailbox.ConversionError) {
            return try IETF.RFC.`5322`.Mailbox(canonical)
        } catch {
            return nil
        }
    }
}

extension Email.Address {

    /// Whether both name the same mailbox, ignoring the display name. The domain is compared
    /// case-insensitively; the local part exactly, as RFC 5321 section 2.4 leaves its case to the host.
    public func matches(_ other: Email.Address) -> Bool {
        canonical.localPart == other.canonical.localPart
            && canonical.domain.name.lowercased() == other.canonical.domain.name.lowercased()
    }
}

extension Email.Address: CustomStringConvertible {

    public var description: String { canonical.description }
}

extension Email.Address {

    /// The address `text` spells, read as an RFC 6531 mailbox.
    public init(_ text: some StringProtocol) throws(IETF.RFC.`6531`.Mailbox.Error) {
        self.init(canonical: try IETF.RFC.`6531`.Mailbox(text))
    }
}

#if !hasFeature(Embedded)
    extension Email.Address: Codable {

        public init(from decoder: any Decoder) throws {
            self.init(rfc6531: try IETF.RFC.`6531`.Mailbox(try decoder.singleValueContainer().decode(String.self)))
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rfc6531.description)
        }
    }
#endif

extension Email.Address {

    public init(_ addrSpec: IETF.RFC.`2822`.AddrSpec) throws(Error) {
        let mailbox: IETF.RFC.`6531`.Mailbox
        do throws(IETF.RFC.`6531`.Mailbox.Error) {
            mailbox = try IETF.RFC.`6531`.Mailbox(addrSpec)
        } catch {
            throw .rfc6531(error)
        }
        self.init(canonical: mailbox)
    }
}

extension Email.Address {

    public init(rfc5321: IETF.RFC.`5321`.EmailAddress) throws(Error) {
        let mailbox: IETF.RFC.`6531`.Mailbox
        do throws(IETF.RFC.`6531`.Mailbox.Error) {
            mailbox = try IETF.RFC.`6531`.Mailbox(rfc5321)
        } catch {
            throw .rfc6531(error)
        }
        self.init(canonical: mailbox)
    }
}

extension Email.Address {

    public init(rfc5322: IETF.RFC.`5322`.Mailbox) throws(Error) {
        let mailbox: IETF.RFC.`6531`.Mailbox
        do throws(IETF.RFC.`6531`.Mailbox.Error) {
            mailbox = try IETF.RFC.`6531`.Mailbox(rfc5322)
        } catch {
            throw .rfc6531(error)
        }
        self.init(canonical: mailbox)
    }
}

extension Email.Address {

    public init(rfc6531: IETF.RFC.`6531`.Mailbox) {
        self.init(canonical: rfc6531)
    }
}
