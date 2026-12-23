public import IETF_RFC_2045
public import IETF_RFC_2046
public import IETF_RFC_2387
public import IETF_RFC_5322

extension Email.Body {

    public enum Error: Swift::Error, Hashable {

        case empty

        case shownWithoutHTML(IETF.RFC.`5322`.Message.ID)

        case repeatedIdentifier(IETF.RFC.`5322`.Message.ID)

        case unnamedText(IETF.RFC.`2045`.ContentType)

        case composite(IETF.RFC.`2045`.ContentType)

        case header(IETF.RFC.`5322`.Header.Value.Error)

        case multipart(IETF.RFC.`2046`.Multipart.Error)

        case related(IETF.RFC.`2387`.Related.Error)
    }
}

extension Email.Body.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            "A letter has text, HTML or both"

        case .shownWithoutHTML(let id):
            "The attachment \(id) is shown in the letter, which has no HTML to show it"

        case .repeatedIdentifier(let id):
            "Two attachments are named \(id)"

        case .unnamedText(let type):
            "A shown \(type.type)/\(type.subtype) attachment needs a name, else it reads as the letter's text"

        case .composite(let type):
            "A \(type.type)/\(type.subtype) entity cannot be an attachment"

        case .header(let error):
            "Failed to write a part header: \(error)"

        case .multipart(let error):
            "Failed to construct multipart body: \(error)"

        case .related(let error):
            "Failed to relate the shown attachments to the HTML: \(error)"
        }
    }
}
