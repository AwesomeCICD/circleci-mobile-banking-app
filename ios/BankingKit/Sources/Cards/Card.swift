// Card-number helpers: Luhn checksum validation and display masking.
// Mirrors miniapps/payments/src/lib/card.js.

public enum CardNetwork: String, Codable, Sendable, CaseIterable {
    case visa, mastercard, amex, discover, unknown

    public static func detect(_ number: String) -> CardNetwork {
        let digits = Card.digits(number)
        if digits.hasPrefix("4") { return .visa }
        if let two = Int(digits.prefix(2)) {
            if (51...55).contains(two) { return .mastercard }
            if two == 34 || two == 37 { return .amex }
        }
        if digits.hasPrefix("6011") || digits.hasPrefix("65") { return .discover }
        return .unknown
    }
}

public enum Card {
    static func digits(_ number: String) -> String {
        String(number.filter { !$0.isWhitespace })
    }

    /// True for 12-19 digit numbers that pass the Luhn checksum.
    public static func luhnValid(_ number: String) -> Bool {
        let digits = digits(number)
        guard (12...19).contains(digits.count), digits.allSatisfy({ $0.isASCII && $0.isNumber }) else {
            return false
        }
        var sum = 0
        var double = false
        for ch in digits.reversed() {
            var d = Int(String(ch))!
            if double {
                d *= 2
                if d > 9 { d -= 9 }
            }
            sum += d
            double.toggle()
        }
        return sum % 10 == 0
    }

    /// "•••• 1111"
    public static func mask(_ number: String) -> String {
        "•••• \(digits(number).suffix(4))"
    }
}
