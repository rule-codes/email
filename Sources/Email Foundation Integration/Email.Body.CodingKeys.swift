import Email

extension Email.Body {

    enum CodingKeys: String, CodingKey {
        case type, content, charset, multipart
    }
}
