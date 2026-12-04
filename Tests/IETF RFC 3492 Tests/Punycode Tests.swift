import Testing

@testable import IETF_RFC_3492

struct PunycodeTests {
}

extension PunycodeTests {

    @Test
    func `Arabic (Egyptian)`() throws {
        let input =
            "\u{0644}\u{064A}\u{0647}\u{0645}\u{0627}\u{0628}\u{062A}\u{0643}\u{0644}\u{0645}\u{0648}\u{0634}\u{0639}\u{0631}\u{0628}\u{064A}\u{061F}"
        let expected = "egbpdaj6bu4bxfgehfvwxn"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Chinese (simplified)`() throws {
        let input = "\u{4ED6}\u{4EEC}\u{4E3A}\u{4EC0}\u{4E48}\u{4E0D}\u{8BF4}\u{4E2D}\u{6587}"
        let expected = "ihqwcrb4cv8a8dqg056pqjye"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Chinese (traditional)`() throws {
        let input = "\u{4ED6}\u{5011}\u{7232}\u{4EC0}\u{9EBD}\u{4E0D}\u{8AAA}\u{4E2D}\u{6587}"
        let expected = "ihqwctvzc91f659drss3x8bo0yb"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Czech`() throws {
        let input = "Pro\u{010D}prost\u{011B}nemluv\u{00ED}\u{010D}esky"
        let expected = "Proprostnemluvesky-uyb24dma41a"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Hebrew`() throws {
        let input =
            "\u{05DC}\u{05DE}\u{05D4}\u{05D4}\u{05DD}\u{05E4}\u{05E9}\u{05D5}\u{05D8}\u{05DC}\u{05D0}\u{05DE}\u{05D3}\u{05D1}\u{05E8}\u{05D9}\u{05DD}\u{05E2}\u{05D1}\u{05E8}\u{05D9}\u{05EA}"
        let expected = "4dbcagdahymbxekheh6e0a7fei0b"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Hindi (Devanagari)`() throws {
        let input =
            "\u{092F}\u{0939}\u{0932}\u{094B}\u{0917}\u{0939}\u{093F}\u{0928}\u{094D}\u{0926}\u{0940}\u{0915}\u{094D}\u{092F}\u{094B}\u{0902}\u{0928}\u{0939}\u{0940}\u{0902}\u{092C}\u{094B}\u{0932}\u{0938}\u{0915}\u{0924}\u{0947}\u{0939}\u{0948}\u{0902}"
        let expected = "i1baa7eci9glrd9b2ae1bj0hfcgg6iyaf8o0a1dig0cd"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Japanese (kanji and hiragana)`() throws {
        let input =
            "\u{306A}\u{305C}\u{307F}\u{3093}\u{306A}\u{65E5}\u{672C}\u{8A9E}\u{3092}\u{8A71}\u{3057}\u{3066}\u{304F}\u{308C}\u{306A}\u{3044}\u{306E}\u{304B}"
        let expected = "n8jok5ay5dzabd5bym9f0cm5685rrjetr6pdxa"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Korean (Hangul syllables)`() throws {
        let input =
            "\u{C138}\u{ACC4}\u{C758}\u{BAA8}\u{B4E0}\u{C0AC}\u{B78C}\u{B4E4}\u{C774}\u{D55C}\u{AD6D}\u{C5B4}\u{B97C}\u{C774}\u{D574}\u{D55C}\u{B2E4}\u{BA74}\u{C5BC}\u{B9C8}\u{B098}\u{C88B}\u{C744}\u{AE4C}"
        let expected = "989aomsvi5e83db1d2a355cv1e0vak1dwrv93d5xbh15a0dt30a5jpsd879ccm6fea98c"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Russian (Cyrillic)`() throws {
        let input =
            "\u{043F}\u{043E}\u{0447}\u{0435}\u{043C}\u{0443}\u{0436}\u{0435}\u{043E}\u{043D}\u{0438}\u{043D}\u{0435}\u{0433}\u{043E}\u{0432}\u{043E}\u{0440}\u{044F}\u{0442}\u{043F}\u{043E}\u{0440}\u{0443}\u{0441}\u{0441}\u{043A}\u{0438}"
        let expected = "b1abfaaepdrnnbgefbadotcwatmq2g4l"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Spanish`() throws {

        let input = "Porqu\u{00E9}nopuedensimplementehablarenEspa\u{00F1}ol"
        let expected = "PorqunopuedensimplementehablarenEspaol-fmd56a"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Vietnamese`() throws {
        let input =
            "T\u{1EA1}isaoh\u{1ECD}kh\u{00F4}ngth\u{1EC3}ch\u{1EC9}n\u{00F3}iti\u{1EBF}ngVi\u{1EC7}t"
        let expected = "TisaohkhngthchnitingVit-kjcr8268qyxafd2f1b9g"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Japanese (3 characters)`() throws {
        let input = "\u{0033}\u{5E74}\u{0042}\u{7D44}\u{91D1}\u{516B}\u{5148}\u{751F}"
        let expected = "3B-ww4c5e180e575a65lsy2b"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Japanese (symbols and hiragana)`() throws {
        let input = "\u{5B89}\u{5BA4}\u{5948}\u{7F8E}\u{6075}-with-SUPER-MONKEYS"
        let expected = "-with-SUPER-MONKEYS-pc58ag80a8qai00g7n9n"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Japanese (Hello Another Way)`() throws {
        let input = "Hello-Another-Way-\u{305D}\u{308C}\u{305E}\u{308C}\u{306E}\u{5834}\u{6240}"
        let expected = "Hello-Another-Way--fc4qua05auwb3674vfr0b"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Japanese (Hiragana Maji)`() throws {
        let input = "\u{3072}\u{3068}\u{3064}\u{5C4B}\u{6839}\u{306E}\u{4E0B}\u{0032}"
        let expected = "2-u9tlzr9756bt3uc0v"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Japanese (Maji)`() throws {
        let input = "Maji\u{3067}Koi\u{3059}\u{308B}5\u{79D2}\u{524D}"
        let expected = "MajiKoi5-783gue6qz075azm5e"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Japanese (Pafikaria)`() throws {
        let input = "\u{30D1}\u{30D5}\u{30A3}\u{30FC}de\u{30EB}\u{30F3}\u{30D0}"
        let expected = "de-jg4avhby1noc0d"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Japanese (Sono Speed)`() throws {
        let input = "\u{305D}\u{306E}\u{30B9}\u{30D4}\u{30FC}\u{30C9}\u{3067}"
        let expected = "d9juau41awczczp"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `Greek`() throws {
        let input = "\u{03b5}\u{03bb}\u{03bb}\u{03b7}\u{03bd}\u{03b9}\u{03ba}\u{03ac}"
        let expected = "hxargifdar"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }

    @Test
    func `ASCII only string`() throws {

        let input = "example"
        let encoded = try Punycode.encode(input)
        #expect(encoded == "example-")
        #expect(try Punycode.decode(encoded) == input)

    }

    @Test
    func `Empty string`() throws {
        let input = ""
        let encoded = try Punycode.encode(input)
        #expect(encoded.isEmpty)

        let decoded = try Punycode.decode(encoded)
        #expect(decoded == input)
    }

    @Test
    func `Single non-ASCII character`() throws {

        let input = "ü"
        let encoded = try Punycode.encode(input)

        let decoded = try Punycode.decode(encoded)
        #expect(decoded == input)
    }

    @Test
    func `Common domain: münchen`() throws {
        let input = "münchen"
        let expected = "mnchen-3ya"

        let encoded = try Punycode.encode(input)
        #expect(encoded == expected)

        let decoded = try Punycode.decode(expected)
        #expect(decoded == input)
    }
}
