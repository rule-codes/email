public import Byte
public import IETF_RFC_2045
public import IETF_RFC_2046
public import IETF_RFC_5322

extension Email {

    public enum Body: Hashable, Sendable {

        case text([Byte], charset: IETF.RFC.`2045`.Charset = .utf8)

        case html([Byte], charset: IETF.RFC.`2045`.Charset = .utf8)

        case multipart(IETF.RFC.`2046`.Multipart)
    }
}

extension Email.Body {

    public var contentType: IETF.RFC.`2045`.ContentType {
        switch self {
        case .text(_, let charset):
            return IETF.RFC.`2045`.ContentType(
                // swift-linter:disable:next unchecked call site
                // REASON: the bottom-out of a body's content type: type and subtype are the valid tokens "text" and "plain", and the charset is an IETF.RFC.`2045`.Charset, already checked; ietf-rfc-2045 has no checked initializer that does not throw for these parts.
                __unchecked: (),
                type: "text",
                subtype: "plain",
                parameters: [.charset: charset.description]
            )

        case .html(_, let charset):
            return IETF.RFC.`2045`.ContentType(
                // swift-linter:disable:next unchecked call site
                // REASON: the bottom-out of a body's content type: type and subtype are the valid tokens "text" and "html", and the charset is an IETF.RFC.`2045`.Charset, already checked; ietf-rfc-2045 has no checked initializer that does not throw for these parts.
                __unchecked: (),
                type: "text",
                subtype: "html",
                parameters: [.charset: charset.description]
            )

        case .multipart(let multipart):
            return multipart.contentType
        }
    }

    /// `7bit` when every byte of a text or HTML body is ASCII, `8bit` otherwise.
    public var transferEncoding: IETF.RFC.`2045`.ContentTransferEncoding? {
        switch self {
        case .text(let bytes, _), .html(let bytes, _):
            return bytes.allSatisfy { $0.bitPattern < 0x80 } ? .sevenBit : .eightBit

        case .multipart:
            return nil
        }
    }

    /// The header fields that describe the body: `Content-Type`, and `Content-Transfer-Encoding` when the body has one.
    public var headers: [IETF.RFC.`5322`.Header] {
        var result: [IETF.RFC.`5322`.Header] = []
        result[.contentType] = IETF.RFC.`5322`.Header.Value(rawValue: contentType.description)
        if let transferEncoding {
            result[.contentTransferEncoding] = IETF.RFC.`5322`.Header.Value(rawValue: transferEncoding.description)
        }
        return result
    }
}

extension Email.Body {

    public static func text(
        _ content: some StringProtocol,
        charset: IETF.RFC.`2045`.Charset = .utf8
    ) -> Self {
        .text(content.utf8.map(Byte.init(bitPattern:)), charset: charset)
    }

    public static func html(
        _ content: some StringProtocol,
        charset: IETF.RFC.`2045`.Charset = .utf8
    ) -> Self {
        .html(content.utf8.map(Byte.init(bitPattern:)), charset: charset)
    }

    @available(*, deprecated, renamed: "text(_:charset:)")
    public static func textData(_ content: [Byte], charset: IETF.RFC.`2045`.Charset = .utf8) -> Self {
        .text(content, charset: charset)
    }

    @available(*, deprecated, renamed: "html(_:charset:)")
    public static func htmlData(_ content: [Byte], charset: IETF.RFC.`2045`.Charset = .utf8) -> Self {
        .html(content, charset: charset)
    }
}

extension Email.Body {

    var bytes: [Byte] {
        switch self {
        case .text(let bytes, _), .html(let bytes, _):
            return bytes

        case .multipart(let multipart):
            return [Byte](multipart)
        }
    }
}

extension Email.Body: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        self = .text(value)
    }
}
