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
            (isUTF8(octets) ? WHATWG.Encoding.Encoding.utf8 : .windows1252).decode(octets)
        }

        private static func isUTF8(_ octets: [Byte]) -> Bool {
            var units = octets.lazy.map { $0.bitPattern }.makeIterator()
            var decoder = UTF8()
            while true {
                switch decoder.decode(&units) {
                case .scalarValue: continue
                case .emptyInput: return true
                case .error: return false
                }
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
                return String(decoding: word.text.map { $0.byte.bitPattern }, as: UTF8.self)
            }
        }
    }
#endif
