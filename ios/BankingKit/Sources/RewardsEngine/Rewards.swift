// Card rewards: points accrue on the pre-fee payment amount.

import BankingCore
import Payments

public enum RewardsCalculator {
    /// One point per whole dollar, doubled for amounts of $100 or more.
    public static func points(for payment: Payment) -> Int {
        let dollars = Int(payment.amountCents / 100)
        return payment.amountCents >= 10_000 ? dollars * 2 : dollars
    }
}
