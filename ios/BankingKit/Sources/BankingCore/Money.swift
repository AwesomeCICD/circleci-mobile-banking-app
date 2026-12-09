// Money is handled in integer minor units (cents) everywhere to avoid float drift.
// Mirrors miniapps/payments/src/lib/currency.js and miniapps/transfers/src/lib/currency.js.

import Foundation

public enum MoneyError: Error, Equatable, Sendable {
    case invalidAmount(String)
    case invalidRate(Double)
    case currencyMismatch(CurrencyCode, CurrencyCode)
}

/// An amount of money in integer minor units (for example cents) of a single currency.
public struct Money: Hashable, Codable, Sendable, Comparable, CustomStringConvertible {
    public var minorUnits: Int64
    public var currency: CurrencyCode

    public init(minorUnits: Int64, currency: CurrencyCode = .usd) {
        self.minorUnits = minorUnits
        self.currency = currency
    }

    public static func zero(_ currency: CurrencyCode = .usd) -> Money {
        Money(minorUnits: 0, currency: currency)
    }

    public var isNegative: Bool { minorUnits < 0 }

    public static func < (lhs: Money, rhs: Money) -> Bool {
        precondition(lhs.currency == rhs.currency, "cannot compare \(lhs.currency) with \(rhs.currency)")
        return lhs.minorUnits < rhs.minorUnits
    }

    public func adding(_ other: Money) throws -> Money {
        guard other.currency == currency else {
            throw MoneyError.currencyMismatch(currency, other.currency)
        }
        return Money(minorUnits: minorUnits + other.minorUnits, currency: currency)
    }

    public func subtracting(_ other: Money) throws -> Money {
        guard other.currency == currency else {
            throw MoneyError.currencyMismatch(currency, other.currency)
        }
        return Money(minorUnits: minorUnits - other.minorUnits, currency: currency)
    }

    public var description: String { MoneyFormatter.format(self) }
}

public enum MoneyParser {
    /// Parses a decimal major-unit string ("12.34") into minor units, rounding half away from zero.
    public static func parseAmount(_ input: String) throws -> Int64 {
        let trimmed = input.trimmingCharacters(in: .whitespaces)
        guard let value = Double(trimmed), value.isFinite else {
            throw MoneyError.invalidAmount(input)
        }
        return Int64((value * 100).rounded(.toNearestOrAwayFromZero))
    }
}

public enum CurrencyConverter {
    /// Converts an amount with a decimal rate, rounding to the nearest minor unit.
    public static func convert(_ amountMinorUnits: Int64, rate: Double) throws -> Int64 {
        guard rate > 0, rate.isFinite else {
            throw MoneyError.invalidRate(rate)
        }
        return Int64((Double(amountMinorUnits) * rate).rounded(.toNearestOrAwayFromZero))
    }

    public static func convert(_ money: Money, to target: CurrencyCode, rate: Double) throws -> Money {
        Money(minorUnits: try convert(money.minorUnits, rate: rate), currency: target)
    }
}
