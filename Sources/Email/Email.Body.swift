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
                do throws(IETF.RFC.`2045`.ContentType.Error) {
                    return try IETF.RFC.`2045`.ContentType(
                        type: "text",
                        subtype: "plain",
                        parameters: [.charset: charset.description]
                    )
                } catch {
                    throw .invalidParameterValue(name: "charset", value: charset.description)
                }

            case .html(_, let charset):
                do throws(IETF.RFC.`2045`.ContentType.Error) {
                    return try IETF.RFC.`2045`.ContentType(
                        type: "text",
                        subtype: "html",
                        parameters: [.charset: charset.description]
                    )
                } catch {
                    throw .invalidParameterValue(name: "charset", value: charset.description)
                }

            case .multipart(let multipart):
                return try multipart.contentType
            }
        }
    }

    public var transferEncoding: IETF.RFC.`2045`.ContentTransferEncoding? {
        switch self {
        case .text(let bytes, _), .html(let bytes, _):
            return IETF.RFC.`2046`.BodyPart.Content(text: bytes).textTransferEncoding

        case .multipart(let multipart):
            let encoding = multipart.transferEncoding
            return encoding == .sevenBit ? nil : encoding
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

    public static func text(_ content: some StringProtocol) -> Self {
        .text(content.utf8.map(Byte.init(bitPattern:)), charset: .utf8)
    }

    public static func html(_ content: some StringProtocol) -> Self {
        .html(content.utf8.map(Byte.init(bitPattern:)), charset: .utf8)
    }
}

extension Email.Body {

    var bytes: [Byte] {
        switch self {
        case .text(let bytes, _), .html(let bytes, _):
            let content = IETF.RFC.`2046`.BodyPart.Content(text: bytes)
            return content.textTransferEncoding == .quotedPrintable
                ? IETF.RFC.`2046`.QuotedPrintable.encode(content.rawValue)
                : content.rawValue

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
            guard subtype == "plain", Self.readable(charset) else { return nil }
            return String(decoding: bytes.map(\.bitPattern), as: UTF8.self)

        case .html(let bytes, let charset):
            guard subtype == "html", Self.readable(charset) else { return nil }
            return String(decoding: bytes.map(\.bitPattern), as: UTF8.self)

        case .multipart(let multipart):
            guard multipart.subtype == .alternative else { return nil }
            let part = multipart.parts.first(where: { part in
                let type = part.contentType ?? .textPlain
                return type.isText && type.subtype.description == subtype
            })
            guard let part, Self.readable(part.contentType?.charset ?? .usASCII) else { return nil }
            return part.content.description
        }
    }

    static func readable(_ charset: IETF.RFC.`2045`.Charset) -> Bool {
        charset == .utf8 || charset == .usASCII
    }
}
