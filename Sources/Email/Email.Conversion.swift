extension Email {

    public enum Conversion {}
}

extension Email {

    @available(*, deprecated, renamed: "Email.Conversion.Error")
    public typealias ConversionError = Email.Conversion.Error
}
