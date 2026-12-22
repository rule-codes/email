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
            return holdsReplacementCharacter(utf8.utf8) ? WHATWG.Encoding.Encoding.windows1252.decode(octets) : utf8
        }

        private static func holdsReplacementCharacter(_ units: String.UTF8View) -> Bool {
            zip(units, zip(units.dropFirst(), units.dropFirst(2))).contains { first, rest in
                first == 0xEF && rest.0 == 0xBF && rest.1 == 0xBD
            }
        }

        static func header(_ value: [Byte]) -> String {
            guard mayHoldEncodedWord(value) else { return raw(value) }
            return IETF.RFC.`2047`.Text(value).segments.reduce(into: "") { text, segment in
                switch segment {
                case .text(let octets):
                    text += raw(octets)

                case .word(let word):
                    text += Self.word(word)
                }
            }
        }

        private static func mayHoldEncodedWord(_ value: [Byte]) -> Bool {
            zip(value, value.dropFirst()).contains { $0.bitPattern == 0x3D && $1.bitPattern == 0x3F }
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
