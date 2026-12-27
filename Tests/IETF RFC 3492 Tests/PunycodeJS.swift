import Byte
import Foundation
import IETF_RFC_8259
import Testing

enum PunycodeJS {
    static let repository = "https://github.com/servo/rust-url"
    static let commit = "a714e477d1c0413a5bc190d50ca6fbca19fd6892"
    static let path = "idna/tests/punycode_tests.json, copied from https://github.com/mathiasbynens/punycode.js"
    static let licence = "MIT, copies in Fixtures/rust-url LICENSE-MIT and Fixtures/punycode.js LICENSE-MIT"
}

extension PunycodeJS {
    struct Sample {
        let decoded: String
        let encoded: String
    }

    static func samples() throws -> [Sample] {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Fixtures/punycode_tests.json")
        let suite = try IETF.RFC.`8259`.Decode.parse(Data(contentsOf: file).map { Byte($0) })
        return try #require(suite.array).map { item in
            Sample(decoded: try #require(item["decoded"]?.string), encoded: try #require(item["encoded"]?.string))
        }
    }
}
