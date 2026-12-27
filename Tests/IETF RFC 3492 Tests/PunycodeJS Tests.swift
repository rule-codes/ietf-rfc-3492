import IETF_RFC_3492
import Testing

@Suite struct `PunycodeJS Tests` {
    @Test
    func `every sample, those of RFC 3492 section 7.1 among them, is encoded and decoded as given`() throws {
        let samples = try PunycodeJS.samples()
        for sample in samples {
            #expect(try Punycode.encode(sample.decoded).utf8.elementsEqual(sample.encoded.utf8))
            #expect(try Punycode.decode(sample.encoded).utf8.elementsEqual(sample.decoded.utf8))
        }
        #expect(samples.count == 25)
    }

    @Test
    func `RFC 3492 section 7.1 I as printed, with its capital D, decodes to the Russian sample`() throws {
        let samples = try PunycodeJS.samples()
        let printed = "b1abfaaepdrnnbgefbaDotcwatmq2g4l"
        let russian = try #require(samples.first { $0.encoded == "b1abfaaepdrnnbgefbadotcwatmq2g4l" })
        #expect(try Punycode.decode(printed).utf8.elementsEqual(russian.decoded.utf8))
    }
}
