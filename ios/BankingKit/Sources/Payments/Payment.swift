// Assembles a payment from a raw amount and card number, applying the processing
// fee and masking the card for display. Mirrors miniapps/payments/src/lib/payment.js.

import BankingCore
import Cards
import Fees

public enum PaymentError: Error, Equatable, Sendable {
    case invalidCardNumber
    case nonPositiveAmount
}

public struct Payment: Hashable, Codable, Sendable {
    public let amountCents: Int64
    public let feeCents: Int64
    public let totalCents: Int64
    public let card: String
    public let network: CardNetwork

    public static func build(amountCents: Int64, cardNumber: String) throws -> Payment {
        guard Card.luhnValid(cardNumber) else { throw PaymentError.invalidCardNumber }
        guard amountCents > 0 else { throw PaymentError.nonPositiveAmount }
        return Payment(
            amountCents: amountCents,
            feeCents: Fees.cardFeeCents(amountCents),
            totalCents: Fees.totalWithFee(amountCents),
            card: Card.mask(cardNumber),
            network: CardNetwork.detect(cardNumber)
        )
    }

    /// "•••• 1111 — $13.69 (incl. $0.69 fee)"
    public var summary: String {
        "\(card) — \(MoneyFormatter.formatUSD(totalCents)) (incl. \(MoneyFormatter.formatUSD(feeCents)) fee)"
    }
}
