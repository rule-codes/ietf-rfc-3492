public import IETF_RFC

extension IETF.RFC {
    public enum `3492` {}
}

extension IETF.RFC.`3492` {

    private static var base: UInt64 { 36 }
    private static var tmin: UInt64 { 1 }
    private static var tmax: UInt64 { 26 }
    private static var skew: UInt64 { 38 }
    private static var damp: UInt64 { 700 }
    private static var initialBias: UInt64 { 72 }
    private static var initialN: UInt32 { 128 }
    private static var limit: UInt64 { 0xFFFF_FFFF }
    private static let delimiter: Character = "-"
    private static let delimiterByte = UInt8(ascii: "-")
}

extension IETF.RFC.`3492` {

    public static func encode(_ input: String) throws(Error) -> String {
        var output = ""
        // swift-linter:disable:next string utf8 scanning
        // REASON: RFC 3492 section 6.3 defines the encoding over code points, so the scalar view is the unit of the algorithm.
        let scalars = input.unicodeScalars

        var total: UInt64 = 0
        var basicLength: UInt64 = 0
        for scalar in scalars {
            total += 1
            if scalar.value < 0x80 {
                output.unicodeScalars.append(scalar)
                basicLength += 1
            }
        }

        var handledCount = basicLength

        if handledCount > 0 {
            output.append(delimiter)
        }

        if handledCount == total {
            return output
        }

        var n = initialN
        var delta: UInt64 = 0
        var bias = initialBias

        while handledCount < total {

            var distance = UInt32.max
            for scalar in scalars where scalar.value >= n {
                distance = min(distance, scalar.value - n)
            }

            let step = UInt64(distance).multipliedReportingOverflow(by: handledCount + 1)
            guard !step.overflow, step.partialValue <= limit else { throw Error.overflow }
            delta &+= step.partialValue
            n &+= distance

            for scalar in scalars {
                if scalar.value < n {
                    delta &+= 1
                } else if scalar.value == n {
                    guard delta <= limit else { throw Error.overflow }

                    var q = delta
                    var k = base

                    while true {
                        let t = min(excess(k: k, bias: bias), tmax)
                        let span = base - t
                        if q < t {
                            break
                        }

                        let digit = t + ((q - t) % span)
                        output.unicodeScalars.append(digitToScalar(digit))

                        q = (q - t) / span
                        k &+= base
                    }

                    output.unicodeScalars.append(digitToScalar(q))
                    bias = adapt(
                        delta: delta,
                        numPoints: handledCount + 1,
                        firstTime: handledCount == basicLength
                    )
                    delta = 0
                    handledCount += 1
                }
            }

            delta &+= 1
            n &+= 1
        }

        return output
    }

    public static func decode(_ input: String) throws(Error) -> String {

        let bytes = input.utf8
        var output: [Unicode.Scalar] = []
        output.reserveCapacity(bytes.count)
        var position = bytes.startIndex

        if let delimiterIndex = bytes.lastIndex(of: delimiterByte), delimiterIndex > bytes.startIndex {
            for byte in bytes[..<delimiterIndex] {
                guard byte < 0x80 else { throw Error.badInput }
                output.append(Unicode.Scalar(byte))
            }
            position = bytes.index(after: delimiterIndex)
        }

        var n = UInt64(initialN)
        var i: UInt64 = 0
        var bias = initialBias

        while position < bytes.endIndex {
            var delta: UInt64 = 0
            var w: UInt64 = 1
            var k = base
            var terminated = false

            while position < bytes.endIndex {
                let byte = bytes[position]
                position = bytes.index(after: position)

                let digit = try byteToDigit(byte)
                delta &+= digit &* w
                guard i &+ delta <= limit else { throw Error.overflow }

                let t = min(excess(k: k, bias: bias), tmax)
                if digit < t {
                    terminated = true
                    break
                }

                w &*= base - t
                k &+= base
            }
            guard terminated else { throw Error.invalidEncoding }

            let numPoints = UInt64(output.count) + 1
            bias = adapt(delta: delta, numPoints: numPoints, firstTime: i == 0)
            i &+= delta
            n &+= i / numPoints
            let index = i % numPoints

            guard let value = UInt32(exactly: n) else { throw Error.overflow }
            guard let scalar = Unicode.Scalar(value) else { throw Error.badInput }
            output.insert(scalar, at: Int(index))
            i = index &+ 1
        }

        return Self.string(output)
    }

    private static func string(_ scalars: [Unicode.Scalar]) -> String {
        var result = ""
        for scalar in scalars {
            result.unicodeScalars.append(scalar)
        }
        return result
    }
}

extension IETF.RFC.`3492` {

    private static func excess(k: UInt64, bias: UInt64) -> UInt64 {
        max(k, bias &+ tmin) &- bias
    }

    private static func adapt(delta: UInt64, numPoints: UInt64, firstTime: Bool) -> UInt64 {
        let delta = firstTime ? delta / damp : delta / 2
        return bias(delta: delta &+ delta / numPoints, k: 0)
    }

    private static func bias(delta: UInt64, k: UInt64) -> UInt64 {
        guard delta > ((base - tmin) * tmax) / 2 else {
            return k &+ (((base - tmin + 1) * delta) / (delta + skew))
        }
        return bias(delta: delta / (base - tmin), k: k &+ base)
    }

    private static func digitToScalar(_ digit: UInt64) -> Unicode.Scalar {
        Unicode.Scalar(UInt8(truncatingIfNeeded: digit < 26 ? digit &+ 0x61 : digit &+ 0x16))
    }

    private static func byteToDigit(_ ascii: UInt8) throws(Error) -> UInt64 {
        if ascii >= 0x41 && ascii <= 0x5A {
            return UInt64(ascii - 0x41)
        } else if ascii >= 0x61 && ascii <= 0x7A {
            return UInt64(ascii - 0x61)
        } else if ascii >= 0x30 && ascii <= 0x39 {
            return UInt64(ascii - 0x30) + 26
        } else {
            throw Error.badInput
        }
    }
}

public typealias Punycode = IETF.RFC.`3492`
