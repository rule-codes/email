extension Email.Body {

    /// Builds the text of a plain text body line by line: each line, and each loop iteration, is joined by a newline.
    @resultBuilder
    public enum Builder {}
}

extension Email.Body.Builder {

    public static func buildBlock(_ components: String...) -> String {
        components.joined(separator: "\n")
    }

    public static func buildExpression(_ expression: String) -> String {
        expression
    }

    public static func buildOptional(_ component: String?) -> String {
        component ?? ""
    }

    public static func buildEither(first component: String) -> String {
        component
    }

    public static func buildEither(second component: String) -> String {
        component
    }

    public static func buildArray(_ components: [String]) -> String {
        components.joined(separator: "\n")
    }
}
