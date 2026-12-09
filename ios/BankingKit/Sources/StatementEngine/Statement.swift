// Renders a period statement from ledger postings.

import AccountLedger
import BankingCore

public struct StatementLine: Hashable, Sendable {
    public var memo: String
    public var signedAmount: Money
}

public enum StatementRenderer {
    public static func lines(for account: String, in ledger: Ledger) -> [StatementLine] {
        ledger.postings.compactMap { p in
            if p.creditAccount == account { return StatementLine(memo: p.memo, signedAmount: p.amount) }
            if p.debitAccount == account {
                return StatementLine(memo: p.memo, signedAmount: Money(minorUnits: -p.amount.minorUnits, currency: p.amount.currency))
            }
            return nil
        }
    }

    public static func render(account: String, ledger: Ledger) -> String {
        let body = lines(for: account, in: ledger).map { "\($0.memo)\t\(MoneyFormatter.format($0.signedAmount))" }
        return (["Statement for \(account)"] + body + ["Closing balance\t\(ledger.balance(of: account))"]).joined(separator: "\n")
    }
}
