import Email
import Testing

enum `Builder Tests` {}

extension `Builder Tests` {
    @Suite
    struct Test {
        @Suite
        struct Unit {}

        @Suite
        struct `Edge Case` {}

        @Suite
        struct Integration {}
    }
}

extension `Builder Tests`.Test.Unit {
    @Test
    func `lines join with newlines`() {
        @Email.Body.Builder
        func text() -> String {
            "first"
            "second"
        }
        #expect(text() == "first\nsecond")
    }

    @Test
    func `arrays join with newlines`() {
        @Email.Body.Builder
        func text() -> String {
            for word in ["a", "b", "c"] {
                word
            }
        }
        #expect(text() == "a\nb\nc")
    }
}

extension `Builder Tests`.Test.`Edge Case` {
    @Test
    func `optional and conditional branches build`() {
        @Email.Body.Builder
        func text(include: Bool) -> String {
            "always"
            if include {
                "sometimes"
            }
        }
        #expect(text(include: true) == "always\nsometimes")
        #expect(text(include: false) == "always\n")
    }

    @Test
    func `each side of a choice builds its own lines`() {
        @Email.Body.Builder
        func text(first: Bool) -> String {
            if first {
                "first"
            } else {
                "second"
            }
        }
        #expect(text(first: true) == "first")
        #expect(text(first: false) == "second")
    }
}
