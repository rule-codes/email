public import Email
import IETF_RFC_5322
import IETF_RFC_5322_Foundation_Integration

extension Email: Encodable, Decodable {

    private enum CodingKeys: String, CodingKey {
        case to, from, replyTo, cc, bcc, date, subject, body, additionalHeaders
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        try self.init(
            to: container.decode([Email.Address].self, forKey: .to),
            from: container.decode(Email.Address.self, forKey: .from),
            replyTo: container.decodeIfPresent(Email.Address.self, forKey: .replyTo),
            cc: container.decodeIfPresent([Email.Address].self, forKey: .cc),
            bcc: container.decodeIfPresent([Email.Address].self, forKey: .bcc),
            date: container.decode(IETF.RFC.`5322`.DateTime.self, forKey: .date),
            subject: container.decode(String.self, forKey: .subject),
            body: container.decode(Email.Body.self, forKey: .body),
            additionalHeaders: container.decode([IETF.RFC.`5322`.Header].self, forKey: .additionalHeaders)
        )
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(to, forKey: .to)
        try container.encode(from, forKey: .from)
        try container.encodeIfPresent(replyTo, forKey: .replyTo)
        try container.encodeIfPresent(cc, forKey: .cc)
        try container.encodeIfPresent(bcc, forKey: .bcc)
        try container.encode(date, forKey: .date)
        try container.encode(subject, forKey: .subject)
        try container.encode(body, forKey: .body)
        try container.encode(additionalHeaders, forKey: .additionalHeaders)
    }
}
