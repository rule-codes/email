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
        get throws(IETF.RFC.`2046`.Multipart.Error) {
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
                return try multipart.contentType
            }
        }
    }

    public var transferEncoding: IETF.RFC.`2045`.ContentTransferEncoding? {
        switch self {
        case .text(let bytes, _), .html(let bytes, _):
            return bytes.allSatisfy { $0.bitPattern < 0x80 } ? .sevenBit : .eightBit

        case .multipart:
            return nil
        }
    }

    public var headers: IETF.RFC.`5322`.Headers {
        get throws(IETF.RFC.`2046`.Multipart.Error) {
            let type = IETF.RFC.`5322`.Header.Value(rawValue: try contentType.description)
                .map { IETF.RFC.`5322`.Header(name: .contentType, value: $0) }
            let encoding =
                transferEncoding
                .flatMap { IETF.RFC.`5322`.Header.Value(rawValue: $0.description) }
                .map { IETF.RFC.`5322`.Header(name: .contentTransferEncoding, value: $0) }
            switch (type, encoding) {
            case (let type?, let encoding?): return [type, encoding]
            case (let type?, nil): return [type]
            case (nil, let encoding?): return [encoding]
            case (nil, nil): return []
            }
        }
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

extension Email.Body {

    public func text(of subtype: some StringProtocol) -> String? {
        let subtype = subtype.lowercased()
        switch self {
        case .text(let bytes, let charset):
            guard subtype == "plain", Self.readable(charset, nil) else { return nil }
            return String(decoding: bytes.map(\.bitPattern), as: UTF8.self)

        case .html(let bytes, let charset):
            guard subtype == "html", Self.readable(charset, nil) else { return nil }
            return String(decoding: bytes.map(\.bitPattern), as: UTF8.self)

        case .multipart(let multipart):
            guard multipart.subtype == .alternative else { return nil }
            let part = multipart.parts.first { part in
                part.contentType?.type.lowercased() == "text" && part.contentType?.subtype.lowercased() == subtype
            }
            guard let part, Self.readable(part.contentType?.charset ?? .usASCII, part.transferEncoding) else { return nil }
            return part.content.description
        }
    }

    static func readable(_ charset: IETF.RFC.`2045`.Charset, _ encoding: IETF.RFC.`2045`.ContentTransferEncoding?) -> Bool {
        switch encoding {
        case nil, .sevenBit, .eightBit, .binary: charset == .utf8 || charset == .usASCII
        case .quotedPrintable, .base64: false
        }
    }
}
