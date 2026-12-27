import Testing

@testable import IETF_RFC_3492

enum `Punycode Boundary Tests` {}

extension `Punycode Boundary Tests` {
    @Suite
    struct `Punycode boundaries` {
        @Test
        func `empty input encodes and decodes to empty`() throws {
            #expect(try Punycode.encode("").isEmpty)
            #expect(try Punycode.decode("").isEmpty)
        }

        @Test
        func `a delimited all-basic input decodes to its basic part`() throws {
            #expect(try Punycode.decode("abc-") == "abc")
            #expect(try Punycode.decode("ABC-def-") == "ABC-def")
        }

        @Test
        func `a single non-basic code point matches the reference encoder`() throws {
            #expect(try Punycode.encode("ü") == "tda")
            #expect(try Punycode.encode("aü") == "a-eha")
            #expect(try Punycode.decode("a-eha") == "aü")
        }

        @Test
        func `a character that is not a base-36 digit is rejected`() {
            #expect(throws: Punycode.Error.self) { try Punycode.decode("a-!") }
        }

        @Test
        func `a non-basic code point before the delimiter is rejected`() {
            #expect(throws: Punycode.Error.self) { try Punycode.decode("ü-a") }
        }

        @Test
        func `a delimiter with no basic code point before it is no digit and is rejected`() {
            #expect(throws: Punycode.Error.badInput) { try Punycode.decode("-") }
            #expect(throws: Punycode.Error.badInput) { try Punycode.decode("-tda") }
        }

        @Test
        func `input that ends inside a delta is rejected`() {
            #expect(throws: Punycode.Error.self) { try Punycode.decode("zzzzzzzzzzzzzzzzz") }
        }

        @Test
        func `a delta too large for 32 bits is an overflow, not a crash`() {
            #expect(throws: Punycode.Error.self) { try Punycode.decode("a-99999999999999999999") }
        }

        @Test
        func `an encoding delta too large for 32 bits is an overflow, not a crash`() {
            let input = String(repeating: "a", count: 4_000) + "\u{10FFFF}"
            #expect(throws: Punycode.Error.overflow) { try Punycode.encode(input) }
        }
    }
}
