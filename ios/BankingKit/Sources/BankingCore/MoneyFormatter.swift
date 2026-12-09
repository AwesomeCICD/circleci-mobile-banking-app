// Display formatting for amounts held in minor units.

public enum MoneyFormatter {
    /// "$12.34" / "-$0.05" — mirrors formatUSD in the payments miniapp.
    public static func formatUSD(_ cents: Int64) -> String {
        let sign = cents < 0 ? "-" : ""
        return "\(sign)$\(majorString(abs(cents), digits: 2))"
    }

    /// "12.34 EUR" — mirrors formatAmount in the transfers miniapp.
    public static func formatAmount(_ minorUnits: Int64, currency: CurrencyCode) -> String {
        let sign = minorUnits < 0 ? "-" : ""
        return "\(sign)\(majorString(abs(minorUnits), digits: currency.minorUnitDigits)) \(currency.rawValue)"
    }

    public static func format(_ money: Money) -> String {
        if money.currency == .usd {
            return formatUSD(money.minorUnits)
        }
        return formatAmount(money.minorUnits, currency: money.currency)
    }

    static func majorString(_ minorUnits: Int64, digits: Int) -> String {
        guard digits > 0 else { return String(minorUnits) }
        var divisor: Int64 = 1
        for _ in 0..<digits { divisor *= 10 }
        let major = minorUnits / divisor
        let minor = String(minorUnits % divisor)
        let padded = String(repeating: "0", count: max(0, digits - minor.count)) + minor
        return "\(major).\(padded)"
    }
}
