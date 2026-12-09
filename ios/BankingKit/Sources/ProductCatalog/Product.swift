// Account products and their fee schedules.

import BankingCore
import Fees

public struct AccountProduct: Hashable, Codable, Sendable {
    public var code: String
    public var name: String
    public var monthlyFee: Money
    public var cardFees: FeeSchedule

    public init(code: String, name: String, monthlyFee: Money, cardFees: FeeSchedule = .standardCard) {
        self.code = code
        self.name = name
        self.monthlyFee = monthlyFee
        self.cardFees = cardFees
    }

    public static let everydayChecking = AccountProduct(code: "CHK-EVERYDAY", name: "Everyday Checking", monthlyFee: .zero())
}
