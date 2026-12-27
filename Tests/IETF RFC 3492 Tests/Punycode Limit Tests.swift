import IETF_RFC_3492
import Testing

enum `Punycode Limit Tests` {}

extension `Punycode Limit Tests` {
    @Suite
    struct `A delta is at most 32 bits` {}
}

extension `Punycode Limit Tests`.`A delta is at most 32 bits` {
    @Test
    func `the largest delta one code point can give is encoded and decoded back`() throws {
        let input = "\u{F008F}" + String(repeating: "a", count: 4_368)
        #expect(try Punycode.decode(Punycode.encode(input)) == input)
    }

    @Test
    func `code points before a non-basic one count towards the delta up to the largest and not past it`() throws {
        let largest = String(repeating: "a", count: 1_822) + "\u{1061C1}" + String(repeating: "a", count: 2_178)
        #expect(try Punycode.decode(Punycode.encode(largest)) == largest)

        let past = String(repeating: "a", count: 1_823) + "\u{1061C1}" + String(repeating: "a", count: 2_177)
        #expect(throws: Punycode.Error.overflow) { try Punycode.encode(past) }
    }

    @Test
    func `the last code point of Unicode is encoded and decoded back`() throws {
        #expect(try Punycode.encode("\u{10FFFF}") == "dn32g")
        #expect(try Punycode.decode("dn32g") == "\u{10FFFF}")
    }

    @Test
    func `a delta that names no Unicode scalar is bad input`() {
        #expect(throws: Punycode.Error.badInput) { try Punycode.decode("ib9b") }
        #expect(throws: Punycode.Error.badInput) { try Punycode.decode("en32g") }
    }

    @Test
    func `a delta that takes the code point past 32 bits is an overflow`() {
        #expect(throws: Punycode.Error.overflow) { try Punycode.decode("k0902716a") }
    }

    @Test
    func `a delta of more digits than fit is an overflow`() {
        #expect(throws: Punycode.Error.overflow) { try Punycode.decode(String(repeating: "9", count: 1_000)) }
    }

    @Test
    func `digits are read in either case`() throws {
        #expect(try Punycode.decode("a-EHA") == "a\u{FC}")
        #expect(try Punycode.decode("MNCHEN-3YA") == "M\u{FC}NCHEN")
    }

    @Test
    func `a delta that adapts to exactly 455 gives the bias of RFC 3492 section 6.1`() throws {
        let input = "\u{F954}aaa\u{F960}"
        #expect(try Punycode.encode(input) == "aaa-981s4b")
        #expect(try Punycode.decode("aaa-981s4b") == input)
    }
}
