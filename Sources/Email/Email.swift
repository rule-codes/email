import IETF_RFC_2045
import IETF_RFC_2046
public import IETF_RFC_5322

public struct Email: Hashable, Sendable, CustomDebugStringConvertible {

    public let to: [Email.Address]

    public let from: Email.Address

    public let replyTo: Email.Address?

    public let cc: [Email.Address]?

    public let bcc: [Email.Address]?

    public let date: IETF.RFC.`5322`.DateTime

    public let subject: String

    public let body: Body

    public let additionalHeaders: [IETF.RFC.`5322`.Header]

    public init(
        to: [Email.Address],
        from: Email.Address,
        replyTo: Email.Address? = nil,
        cc: [Email.Address]? = nil,
        bcc: [Email.Address]? = nil,
        date: IETF.RFC.`5322`.DateTime,
        subject: some StringProtocol,
        body: Body,
        additionalHeaders: [IETF.RFC.`5322`.Header] = []
    ) throws(Error) {
        guard !to.isEmpty else {
            throw .emptyRecipients
        }

        self.to = to
        self.from = from
        self.replyTo = replyTo
        self.cc = cc
        self.bcc = bcc
        self.date = date
        self.subject = String(subject)
        self.body = body
        self.additionalHeaders = additionalHeaders
    }
}

extension Email {

    public init(
        to: [Email.Address],
        from: Email.Address,
        subject: some StringProtocol,
        text: some StringProtocol,
        date: IETF.RFC.`5322`.DateTime,
        additionalHeaders: [IETF.RFC.`5322`.Header] = []
    ) throws(Error) {
        try self.init(
            to: to,
            from: from,
            date: date,
            subject: String(subject),
            body: .text(text),
            additionalHeaders: additionalHeaders
        )
    }

    public init(
        to: [Email.Address],
        from: Email.Address,
        subject: some StringProtocol,
        html: some StringProtocol,
        date: IETF.RFC.`5322`.DateTime,
        additionalHeaders: [IETF.RFC.`5322`.Header] = []
    ) throws(Error) {
        try self.init(
            to: to,
            from: from,
            date: date,
            subject: String(subject),
            body: .html(html),
            additionalHeaders: additionalHeaders
        )
    }

    public init(
        to: [Email.Address],
        from: Email.Address,
        subject: some StringProtocol,
        text: some StringProtocol,
        html: some StringProtocol,
        date: IETF.RFC.`5322`.DateTime,
        additionalHeaders: [IETF.RFC.`5322`.Header] = []
    ) throws(Error) {
        let multipart: IETF.RFC.`2046`.Multipart
        do {
            multipart = try .alternative(textContent: text, htmlContent: html)
        } catch {
            throw .multipart(error)
        }
        try self.init(
            to: to,
            from: from,
            date: date,
            subject: String(subject),
            body: .multipart(multipart),
            additionalHeaders: additionalHeaders
        )
    }
}

extension Email {

    public var debugDescription: String {
        let recipients = to.map(\.address).joined(separator: ", ")
        var parts = ["From: \(from.address)", "To: \(recipients)"]

        if let replyTo {
            parts.append("Reply-To: \(replyTo.address)")
        }
        if let cc, !cc.isEmpty {
            parts.append("CC: \(cc.map(\.address).joined(separator: ", "))")
        }
        if let bcc, !bcc.isEmpty {
            parts.append("BCC: \(bcc.map(\.address).joined(separator: ", "))")
        }

        parts.append("Subject: \"\(subject)\"")

        return parts.joined(separator: " ")
    }
}

extension Email {

    @available(*, deprecated, message: "use additionalHeaders with each field of body.headers set over it")
    public var allHeaders: [IETF.RFC.`5322`.Header] {
        var result = additionalHeaders
        body.headers.forEach { field in
            result[field.name] = field.value
        }
        return result
    }
}
