#if FileSystem
    public import Email_Sending
    public import Email
    public import File_System
    import IETF_RFC_5322

    extension Email {

        /// A sender for development that writes each letter as an RFC 5322 message file, `Letter.eml`, into a folder.
        ///
        /// When that name is taken, the letter goes to the first free name beside it: `Letter 2.eml`, then
        /// `Letter 3.eml`. Each file is written whole and then created exclusively, so no letter overwrites another, also
        /// when two outboxes share the folder.
        public struct Outbox: Email.Sender {

            /// The folder the letters go into. It is created when the first letter is sent.
            public let folder: File.Path

            public init(folder: File.Path) {
                self.folder = folder
            }
        }
    }

    extension Email.Outbox {

        /// Writes `letter` into ``folder``, and returns the file it wrote.
        @discardableResult
        public func write(_ letter: Email) throws(Email.Undelivered) -> File.Path {
            let message: IETF.RFC.`5322`.Message
            do throws(Email.Conversion.Error) {
                message = try IETF.RFC.`5322`.Message(from: letter)
            } catch {
                throw Email.Undelivered("The letter is not a valid message: \(error)")
            }
            var bytes: [Byte] = []
            IETF.RFC.`5322`.Message.serialize(message, into: &bytes)

            do throws(File.System.Create.Directory.Error) {
                try File.System.Create.Directory.create(at: folder, intermediates: true ? .created : .required)
            } catch {
                throw Email.Undelivered("The outbox folder \(folder) cannot be created: \(error)")
            }

            let name = File.Path.Component(unchecked: "Letter.eml")
            let options = File.System.Write.Atomic.Options(strategy: .noClobber)
            var number = 1
            while true {
                let file = folder / name.numbered(Cardinal(UInt(clamping: number)))
                do throws(File.System.Write.Atomic.Error) {
                    try File.System.Write.Atomic.write(bytes.span, to: file, options: options)
                    return file
                } catch  where error.isDestinationExists {
                    number += 1
                } catch {
                    throw Email.Undelivered("The letter cannot be written to \(file): \(error)")
                }
            }
        }

        public func send(_ letter: Email) async throws(Email.Undelivered) {
            try write(letter)
        }
    }
#endif
