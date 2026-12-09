// Card processing fee: 2.9% of the amount plus a flat 30c, rounded to cents.
// Mirrors miniapps/payments/src/lib/fees.js.

import BankingCore

public struct FeeSchedule: Hashable, Codable, Sendable {
    public var basisPoints: Int
    public var flatMinorUnits: Int64

    public init(basisPoints: Int, flatMinorUnits: Int64) {
        self.basisPoints = basisPoints
        self.flatMinorUnits = flatMinorUnits
    }

    /// 2.9% + 30c.
    public static let standardCard = FeeSchedule(basisPoints: 290, flatMinorUnits: 30)

    public func fee(for amountMinorUnits: Int64) -> Int64 {
        let variable = (Double(amountMinorUnits) * Double(basisPoints) / 10_000).rounded(.toNearestOrAwayFromZero)
        return Int64(variable) + flatMinorUnits
    }
}

public enum Fees {
    public static func cardFeeCents(_ amountCents: Int64) -> Int64 {
        FeeSchedule.standardCard.fee(for: amountCents)
    }

    public static func totalWithFee(_ amountCents: Int64) -> Int64 {
        amountCents + cardFeeCents(amountCents)
    }
}
