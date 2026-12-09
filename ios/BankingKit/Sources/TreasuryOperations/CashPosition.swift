// End-of-day cash position across settlement currencies.

import BankingCore

public struct CashPositionSheet: Sendable {
    public private(set) var balances: [CurrencyCode: Int64] = [:]

    public init() {}

    public mutating func post(_ money: Money) {
        balances[money.currency, default: 0] += money.minorUnits
    }

    public func position(in currency: CurrencyCode) -> Money {
        Money(minorUnits: balances[currency] ?? 0, currency: currency)
    }

    /// Currencies whose position is below zero and need funding before cut-off.
    public var shortfalls: [CurrencyCode] {
        balances.filter { $0.value < 0 }.map(\.key).sorted { $0.rawValue < $1.rawValue }
    }
}
