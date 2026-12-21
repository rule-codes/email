import Email

extension Email {

    enum CodingKeys: String, CodingKey {
        case to, from, replyTo, cc, bcc, date, subject, body, additionalHeaders
    }
}
