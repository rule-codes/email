extension Email {

    /// The conversion of an email to an RFC 5322 message, `IETF.RFC.`5322`.Message(from:)`.
    public enum Conversion {}
}

extension Email {

    @available(*, deprecated, renamed: "Email.Conversion.Error")
    public typealias ConversionError = Email.Conversion.Error
}
