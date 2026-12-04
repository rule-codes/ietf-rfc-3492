public import IETF_RFC

extension IETF.RFC {
    /// RFC 3492: Punycode, the Bootstring encoding of Unicode for internationalized domain names.
    public enum `3492` {}
}

extension IETF.RFC.`3492` {

    private static let base: UInt32 = 36
    private static let tmin: UInt32 = 1
    private static let tmax: UInt32 = 26
    private static let skew: UInt32 = 38
    private static let damp: UInt32 = 700
    private static let initialBias: UInt32 = 72
    private static let initialN: UInt32 = 128
    private static let delimiter: Character = "-"
}

extension IETF.RFC.`3492` {

    public static func encode(_ input: String) throws(Error) -> String {
        var output = ""
        // swift-linter:disable:next string utf8 scanning
        // REASON: RFC 3492 section 6.3 defines the encoding over code points, so the scalar view is the unit of the algorithm.
        let scalars = Array(input.unicodeScalars)

        let basicScalars = scalars.filter { $0.value < 0x80 }
        output += String(String.UnicodeScalarView(basicScalars))

        let basicLength = basicScalars.count
        var handledCount = basicLength

        if handledCount > 0 {
            output.append(delimiter)
        }

        if handledCount == scalars.count {
            return output
        }

        var n = initialN
        var delta: UInt32 = 0
        var bias = initialBias

        while handledCount < scalars.count {

            var minScalar = UInt32.max
            for scalar in scalars {
                if scalar.value >= n && scalar.value < minScalar {
                    minScalar = scalar.value
                }
            }

            let step = (minScalar - n).multipliedReportingOverflow(by: UInt32(handledCount + 1))
            let stepped = delta.addingReportingOverflow(step.partialValue)
            guard !step.overflow, !stepped.overflow else { throw Error.overflow }
            delta = stepped.partialValue
            n = minScalar

            for scalar in scalars {
                if scalar.value < n {
                    let incremented = delta.addingReportingOverflow(1)
                    guard !incremented.overflow else { throw Error.overflow }
                    delta = incremented.partialValue
                } else if scalar.value == n {

                    var q = delta
                    var k = base

                    while true {
                        let t = threshold(k: k, bias: bias)
                        if q < t {
                            break
                        }

                        let digit = t + ((q - t) % (base - t))
                        output.append(digitToChar(digit))

                        q = (q - t) / (base - t)
                        k += base
                    }

                    output.append(digitToChar(q))
                    bias = adapt(
                        delta: delta,
                        numPoints: UInt32(handledCount + 1),
                        firstTime: handledCount == basicLength
                    )
                    delta = 0
                    handledCount += 1
                }
            }

            let advanced = delta.addingReportingOverflow(1)
            guard !advanced.overflow else { throw Error.overflow }
            delta = advanced.partialValue
            n += 1
        }

        return output
    }

    public static func decode(_ input: String) throws(Error) -> String {

        if input.isEmpty {
            return input
        }

        var output: [Unicode.Scalar] = []

        if let delimiterIndex = input.lastIndex(of: delimiter) {

            let basicPart = input[..<delimiterIndex]
            for char in basicPart {
                guard let scalar = Unicode.Scalar(String(char)), scalar.value < 0x80 else {
                    throw Error.badInput
                }
                output.append(scalar)
            }
        }

        let nonBasicStart =
            input.lastIndex(of: delimiter)?.utf16Offset(in: input).advanced(by: 1) ?? 0
        let nonBasicPart = String(input.dropFirst(nonBasicStart))

        if nonBasicPart.isEmpty {
            return String(String.UnicodeScalarView(output))
        }

        var n = initialN
        var i: UInt32 = 0
        var bias = initialBias
        var pos = 0

        while pos < nonBasicPart.count {
            let oldi = i
            var w: UInt32 = 1
            var k = base
            var terminated = false

            while pos < nonBasicPart.count {
                let char = nonBasicPart[nonBasicPart.index(nonBasicPart.startIndex, offsetBy: pos)]
                pos += 1

                let digit = try charToDigit(char)
                let product = digit.multipliedReportingOverflow(by: w)
                let sum = i.addingReportingOverflow(product.partialValue)
                guard !product.overflow, !sum.overflow else { throw Error.overflow }
                i = sum.partialValue

                let t = threshold(k: k, bias: bias)
                if digit < t {
                    terminated = true
                    break
                }

                let next = w.multipliedReportingOverflow(by: base - t)
                guard !next.overflow else { throw Error.overflow }
                w = next.partialValue
                k += base
            }
            guard terminated else { throw Error.invalidEncoding }

            bias = adapt(delta: i - oldi, numPoints: UInt32(output.count + 1), firstTime: oldi == 0)
            let advanced = n.addingReportingOverflow(i / UInt32(output.count + 1))
            guard !advanced.overflow else { throw Error.overflow }
            n = advanced.partialValue
            i %= UInt32(output.count + 1)

            guard let scalar = Unicode.Scalar(n) else {
                throw Error.badInput
            }
            output.insert(scalar, at: Int(i))
            i += 1
        }

        return String(String.UnicodeScalarView(output))
    }
}

extension IETF.RFC.`3492` {

    private static func threshold(k: UInt32, bias: UInt32) -> UInt32 {
        return if k <= bias + tmin {
            tmin
        } else if k >= bias + tmax {
            tmax
        } else {
            k - bias
        }
    }

    private static func adapt(delta: UInt32, numPoints: UInt32, firstTime: Bool) -> UInt32 {
        var delta = delta
        delta = firstTime ? delta / damp : delta / 2
        delta += delta / numPoints

        var k: UInt32 = 0
        while delta > ((base - tmin) * tmax) / 2 {
            delta /= (base - tmin)
            k += base
        }

        return k + (((base - tmin + 1) * delta) / (delta + skew))
    }

    private static func digitToChar(_ digit: UInt32) -> Character {

        guard digit < 26 else {
            return Character(UnicodeScalar(UInt8(digit - 26) + UInt8(ascii: "0")))
        }
        return Character(UnicodeScalar(UInt8(digit) + UInt8(ascii: "a")))
    }

    private static func charToDigit(_ char: Character) throws(Error) -> UInt32 {
        guard let ascii = char.asciiValue else {
            throw Error.badInput
        }

        if ascii >= 0x41 && ascii <= 0x5A {
            return UInt32(ascii - 0x41)
        } else if ascii >= 0x61 && ascii <= 0x7A {
            return UInt32(ascii - 0x61)
        } else if ascii >= 0x30 && ascii <= 0x39 {
            return UInt32(ascii - 0x30) + 26
        } else {
            throw Error.badInput
        }
    }
}

/// The name RFC 3492 gives its algorithm: `Punycode.encode(_:)` is `IETF.RFC.`3492`.encode(_:)`.
public typealias Punycode = IETF.RFC.`3492`
