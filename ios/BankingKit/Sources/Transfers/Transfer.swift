// Builds a validated transfer, enforcing IBAN validity and the daily limit.
// Mirrors miniapps/transfers/src/lib/transfer.js.

import BankingCore
import IBAN
import Limits

public enum TransferError: Error, Equatable, Sendable {
    case invalidDestinationIBAN
    case dailyLimitExceeded(remaining: Int64)
}

public struct Transfer: Hashable, Codable, Sendable {
    public let toIban: String
    public let amountCents: Int64
    public let currency: CurrencyCode

    public static func build(
        toIban: String,
        amountCents: Int64,
        currency: CurrencyCode,
        limit: DailyLimit
    ) throws -> Transfer {
        guard IBAN.isStructurallyValid(toIban) else { throw TransferError.invalidDestinationIBAN }
        guard limit.allows(amountCents) else {
            throw TransferError.dailyLimitExceeded(remaining: limit.remaining)
        }
        return Transfer(toIban: IBAN.format(toIban), amountCents: amountCents, currency: currency)
    }

    /// "100.00 EUR → DE89 3704 0044 0532 0130 00"
    public var summary: String {
        "\(MoneyFormatter.formatAmount(amountCents, currency: currency)) → \(toIban)"
    }
}
