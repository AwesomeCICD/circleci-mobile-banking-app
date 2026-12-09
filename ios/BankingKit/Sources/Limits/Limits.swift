// Daily transfer limit checks, all in integer cents.
// Mirrors miniapps/transfers/src/lib/limits.js.

public struct DailyLimit: Hashable, Codable, Sendable {
    public var limitMinorUnits: Int64
    public var spentMinorUnits: Int64

    public init(limitMinorUnits: Int64, spentMinorUnits: Int64 = 0) {
        self.limitMinorUnits = limitMinorUnits
        self.spentMinorUnits = spentMinorUnits
    }

    public var remaining: Int64 { Limits.remainingLimit(spent: spentMinorUnits, limit: limitMinorUnits) }
    public var isExhausted: Bool { remaining == 0 }

    public func allows(_ amountMinorUnits: Int64) -> Bool {
        Limits.withinDailyLimit(amountMinorUnits, spent: spentMinorUnits, limit: limitMinorUnits)
    }

    public mutating func record(_ amountMinorUnits: Int64) {
        spentMinorUnits += amountMinorUnits
    }
}

public enum Limits {
    public static func remainingLimit(spent: Int64, limit: Int64) -> Int64 {
        max(0, limit - spent)
    }

    public static func withinDailyLimit(_ amount: Int64, spent: Int64, limit: Int64) -> Bool {
        spent + amount <= limit
    }
}
