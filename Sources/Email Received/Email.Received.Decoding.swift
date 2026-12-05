#if EmailReceived
    import ASCII
    import Byte
    import Email
    import IETF_RFC_2045
    import IETF_RFC_2047
    import IETF_RFC_2231
    import WHATWG_Encoding

    extension Email.Received {

        enum Decoding {}
    }

    extension Email.Received.Decoding {

        static func text(_ octets: [Byte], charset: IETF.RFC.`2045`.Charset?) -> String {
            switch charset.flatMap({ WHATWG.Encoding.Encoding(label: $0.description) }) {
            case let encoding?: encoding.decode(octets)
            case nil: raw(octets)
            }
        }

        static func raw(_ octets: [Byte]) -> String {
            let utf8 = WHATWG.Encoding.Encoding.utf8.decode(octets)
            let replaced = utf8.utf8.firstRange(of: [0xEF, 0xBF, 0xBD] as [UInt8]) != nil
            return replaced ? WHATWG.Encoding.Encoding.windows1252.decode(octets) : utf8
        }

        static func header(_ value: [Byte]) -> String {
            IETF.RFC.`2047`.Text(value).segments.map { segment in
                switch segment {
                case .text(let octets):
                    raw(octets)

                case .word(let word):
                    Self.word(word)
                }
            }.joined()
        }

        static func word(_ word: IETF.RFC.`2047`.EncodedWord) -> String {
            do throws(IETF.RFC.`2047`.EncodedWord.Error) {
                return text(try word.octets, charset: IETF.RFC.`2231`.Charset(word.charset).name)
            } catch {
                return String(decoding: word.text.map(\.byte.bitPattern), as: UTF8.self)
            }
        }
    }
#endif
