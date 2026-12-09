// Fixed-rate amortization for installment loans, in minor units.

import Foundation
import BankingCore

public enum Amortization {
    /// Level monthly payment for `principal` over `months` at `annualRate` (0.065 = 6.5%).
    public static func monthlyPayment(principal: Money, annualRate: Double, months: Int) -> Money {
        precondition(months > 0, "term must be at least one month")
        let p = Double(principal.minorUnits)
        let r = annualRate / 12
        let payment = r == 0 ? p / Double(months) : p * r / (1 - pow(1 + r, -Double(months)))
        return Money(minorUnits: Int64(payment.rounded()), currency: principal.currency)
    }

    /// Interest charged for one month on an outstanding balance.
    public static func monthlyInterest(balance: Money, annualRate: Double) -> Money {
        Money(minorUnits: Int64((Double(balance.minorUnits) * annualRate / 12).rounded()), currency: balance.currency)
    }
}
