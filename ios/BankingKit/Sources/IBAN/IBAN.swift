// Lightweight IBAN helpers: normalisation, a structural validity check, and the
// ISO 13616 mod-97 checksum. Mirrors miniapps/transfers/src/lib/iban.js.

public struct IBAN: Hashable, Codable, Sendable, CustomStringConvertible {
    public let value: String

    public init?(_ input: String) {
        let normalized = IBAN.normalize(input)
        guard IBAN.isStructurallyValid(normalized) else { return nil }
        value = normalized
    }

    public var countryCode: String { String(value.prefix(2)) }
    public var checkDigits: String { String(value.dropFirst(2).prefix(2)) }
    public var bban: String { String(value.dropFirst(4)) }
    public var description: String { IBAN.format(value) }

    /// Strips whitespace and upper-cases.
    public static func normalize(_ input: String) -> String {
        String(input.filter { !$0.isWhitespace }).uppercased()
    }

    /// Two letters, two digits, then 11-30 alphanumerics.
    public static func isStructurallyValid(_ input: String) -> Bool {
        let iban = Array(normalize(input).unicodeScalars)
        guard iban.count >= 15, iban.count <= 34 else { return false }
        func isUpper(_ s: Unicode.Scalar) -> Bool { s.value >= 65 && s.value <= 90 }
        func isDigit(_ s: Unicode.Scalar) -> Bool { s.value >= 48 && s.value <= 57 }
        guard isUpper(iban[0]), isUpper(iban[1]), isDigit(iban[2]), isDigit(iban[3]) else { return false }
        return iban[4...].allSatisfy { isUpper($0) || isDigit($0) }
    }

    /// ISO 13616 checksum: move the first four characters to the end, map letters to 10-35, mod 97 == 1.
    public static func hasValidChecksum(_ input: String) -> Bool {
        let iban = normalize(input)
        guard isStructurallyValid(iban) else { return false }
        let rearranged = iban.dropFirst(4) + iban.prefix(4)
        var remainder = 0
        for scalar in rearranged.unicodeScalars {
            let v = Int(scalar.value)
            let digits = v >= 65 ? String(v - 55) : String(v - 48)
            for d in digits.unicodeScalars {
                remainder = (remainder * 10 + Int(d.value) - 48) % 97
            }
        }
        return remainder == 1
    }

    /// Groups into blocks of four: "DE89 3704 0044 0532 0130 00".
    public static func format(_ input: String) -> String {
        let iban = Array(normalize(input))
        return stride(from: 0, to: iban.count, by: 4)
            .map { String(iban[$0..<min($0 + 4, iban.count)]) }
            .joined(separator: " ")
    }
}
