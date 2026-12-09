// Card-network chargeback filing windows.

import Cards
import Payments

public enum ChargebackWindow {
    /// Days the cardholder has to dispute a transaction, by network.
    public static func days(for network: CardNetwork) -> Int {
        switch network {
        case .amex: return 90
        default: return 120
        }
    }

    public static func isOpen(for payment: Payment, daysSincePosting: Int) -> Bool {
        daysSincePosting >= 0 && daysSincePosting <= days(for: payment.network)
    }
}
