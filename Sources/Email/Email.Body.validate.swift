import Byte
import IETF_RFC_2045
import IETF_RFC_2046
import IETF_RFC_2183
import IETF_RFC_2231
import IETF_RFC_2387
import IETF_RFC_5322

extension Email.Body {

    public init(
        text: String? = nil,
        html: String? = nil,
        attachments: [Email.Attachment]
    ) throws(Error) {
        try Self.validate(attachments, html: html)
        guard text != nil || html != nil else { throw .empty }

        let shown = attachments.filter { $0.identifier != nil }
        let listed = attachments.filter { $0.identifier == nil }

        let rich: Self? =
            if let html {
                if shown.isEmpty { .html(html) } else { try Self.related(.html(html), shown) }
            } else {
                nil
            }
        let content: Self
        switch (text, rich) {
        case (let text?, let rich?):
            content = .multipart(try Self.multipart(.alternative, [try Self.part(.text(text)), try Self.part(rich)]))

        case (let text?, nil): content = .text(text)
        case (nil, let rich?): content = rich
        case (nil, nil): throw .empty
        }

        guard !listed.isEmpty else {
            self = content
            return
        }
        var parts = [try Self.part(content)]
        for attachment in listed {
            parts.append(try Self.part(attachment))
        }
        self = .multipart(try Self.multipart(.mixed, parts))
    }

    private static func validate(_ attachments: [Email.Attachment], html: String?) throws(Error) {
        var identifiers: Set<IETF.RFC.`5322`.Message.ID> = []
        for attachment in attachments {
            switch attachment.type.type.description.lowercased() {
            case "multipart", "message": throw .composite(attachment.type)
            default: break
            }
            guard let id = attachment.identifier else { continue }
            guard html != nil else { throw .shownWithoutHTML(id) }
            guard identifiers.insert(id).inserted else { throw .repeatedIdentifier(id) }
            if attachment.type.isText, attachment.filename == nil {
                throw .unnamedText(attachment.type)
            }
        }
    }

    private static func related(_ root: Self, _ shown: [Email.Attachment]) throws(Error) -> Self {
        let rootPart = try Self.part(root)
        var parts: [IETF.RFC.`2046`.BodyPart] = []
        for attachment in shown {
            parts.append(try Self.part(attachment))
        }
        do throws(IETF.RFC.`2387`.Related.Error) {
            return .multipart(
                try IETF.RFC.`2387`.Related(rootPart: rootPart, relatedParts: parts, boundary: .random()).multipart
            )
        } catch {
            throw .related(error)
        }
    }

    private static func multipart(
        _ subtype: IETF.RFC.`2046`.Multipart.Subtype,
        _ parts: [IETF.RFC.`2046`.BodyPart]
    ) throws(Error) -> IETF.RFC.`2046`.Multipart {
        do throws(IETF.RFC.`2046`.Multipart.Error) {
            return try IETF.RFC.`2046`.Multipart(subtype: subtype, parts: parts, boundary: .random())
        } catch {
            throw .multipart(error)
        }
    }

    private static func part(_ body: Self) throws(Error) -> IETF.RFC.`2046`.BodyPart {
        switch body {
        case .text(let bytes, _):
            return .init(contentType: .textPlainUTF8, text: String(decoding: bytes.map(\.bitPattern), as: UTF8.self))

        case .html(let bytes, _):
            return .init(contentType: .textHTMLUTF8, text: String(decoding: bytes.map(\.bitPattern), as: UTF8.self))

        case .multipart(let multipart):
            do throws(IETF.RFC.`2046`.Multipart.Error) {
                return .init(
                    headers: .init(
                        contentType: try multipart.contentType,
                        contentTransferEncoding: multipart.transferEncoding
                    ),
                    content: .init([Byte](multipart))
                )
            } catch {
                throw .multipart(error)
            }
        }
    }

    private static func part(_ attachment: Email.Attachment) throws(Error) -> IETF.RFC.`2046`.BodyPart {
        var custom: IETF.RFC.`5322`.Headers = []
        if let id = attachment.identifier {
            do throws(IETF.RFC.`5322`.Header.Value.Error) {
                custom.append(.init(name: .contentId, value: try .init(id.description)))
            } catch {
                throw .header(error)
            }
        }
        return .init(
            headers: .init(
                contentDisposition: .init(
                    type: attachment.identifier == nil ? .attachment : .inline,
                    parameters: Self.parameters(filename: attachment.filename)
                ),
                contentType: attachment.type,
                contentTransferEncoding: .base64,
                custom: custom
            ),
            content: .init(attachment.content)
        )
    }

    // swift-linter:disable:next raw concept
    // REASON: the attachment's name on its way into the header; see Email.Attachment.filename.
    private static func parameters(filename: String?) -> IETF.RFC.`2183`.Parameters {
        guard let filename else { return .init() }
        if Self.isQuotable(filename) {
            do throws(IETF.RFC.`2183`.Filename.Error) {
                return .init(filename: try .init(filename))
            } catch {}
        }
        let parameter = IETF.RFC.`2231`.Parameter(
            name: "filename",
            charset: .utf8,
            language: nil,
            value: filename.utf8.map(Byte.init(bitPattern:))
        )
        var extended: [IETF.RFC.`2183`.ParameterName: IETF.RFC.`2183`.ParameterValue] = [:]
        for attribute in parameter.attributes {
            extended[.init(__unchecked: (), rawValue: attribute.name)] = .init(__unchecked: (), rawValue: attribute.value)
        }
        return .init(extensionParameters: extended)
    }

    // swift-linter:disable:next raw concept
    // REASON: the attachment's name on its way into the header; see Email.Attachment.filename.
    private static func isQuotable(_ filename: String) -> Bool {
        filename.utf8.count <= 60
            && filename.utf8.allSatisfy { (0x20...0x7E).contains($0) }
            && !zip(filename.utf8, filename.utf8.dropFirst()).contains { $0 == UInt8(ascii: "=") && $1 == UInt8(ascii: "?") }
    }
}
