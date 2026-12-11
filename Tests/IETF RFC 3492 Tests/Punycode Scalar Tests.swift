import Testing

@testable import IETF_RFC_3492

enum `Punycode Scalar Tests` {}

extension `Punycode Scalar Tests` {
    @Suite
    struct `Punycode works on Unicode scalars as given` {
        @Test
        func `encoding neither normalizes nor folds case`() throws {
            #expect(try Punycode.encode("\u{00E9}") != Punycode.encode("e\u{0301}"))
            #expect(try Punycode.encode("\u{00DC}") != Punycode.encode("\u{00FC}"))
            #expect(try Array(Punycode.decode(Punycode.encode("e\u{0301}")).utf8) == Array("e\u{0301}".utf8))
        }

        @Test
        func `encoding and decoding never add or strip the xn-- prefix`() throws {
            #expect(try !Punycode.encode("\u{00FC}").hasPrefix("xn--"))
            #expect(try Punycode.encode("xn--a\u{00FC}").hasPrefix("xn--a-"))
            #expect(try Punycode.decode(Punycode.encode("xn--a\u{00FC}")) == "xn--a\u{00FC}")
        }

        @Test
        func `encoding writes the ASCII scalars first with their case, then a delimiter, then lowercase digits`() throws {
            let encoded = try Punycode.encode("\u{00FC}Ab\u{00E9}C")
            #expect(encoded.hasPrefix("AbC-"))
            let digits = encoded.dropFirst(4)
            #expect(!digits.isEmpty)
            #expect(digits.allSatisfy { $0.isASCII && ($0.isNumber || $0.isLowercase) })
            #expect(try Punycode.decode(encoded) == "\u{00FC}Ab\u{00E9}C")
        }
    }
}
