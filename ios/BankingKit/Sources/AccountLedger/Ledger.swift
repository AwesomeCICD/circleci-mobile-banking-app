// Double-entry ledger: every posting debits one account and credits another.

import BankingCore

public struct Posting: Hashable, Codable, Sendable {
    public var debitAccount: String
    public var creditAccount: String
    public var amount: Money
    public var memo: String

    public init(debitAccount: String, creditAccount: String, amount: Money, memo: String = "") {
        self.debitAccount = debitAccount
        self.creditAccount = creditAccount
        self.amount = amount
        self.memo = memo
    }
}

public struct Ledger: Sendable {
    public private(set) var postings: [Posting] = []
    public let currency: CurrencyCode

    public init(currency: CurrencyCode = .usd) {
        self.currency = currency
    }

    public mutating func post(_ posting: Posting) throws {
        guard posting.amount.currency == currency else {
            throw MoneyError.currencyMismatch(currency, posting.amount.currency)
        }
        postings.append(posting)
    }

    /// Credits minus debits for an account.
    public func balance(of account: String) -> Money {
        let minor = postings.reduce(Int64(0)) { total, p in
            var t = total
            if p.creditAccount == account { t += p.amount.minorUnits }
            if p.debitAccount == account { t -= p.amount.minorUnits }
            return t
        }
        return Money(minorUnits: minor, currency: currency)
    }
}
