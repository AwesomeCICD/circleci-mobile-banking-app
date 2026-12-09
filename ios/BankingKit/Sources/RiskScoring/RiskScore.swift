// Simple transaction risk score: unknown card networks and limit pressure raise the score.

import BankingCore
import Cards
import Limits

public enum RiskScorer {
    /// 0 (low) ... 100 (high).
    public static func score(cardNumber: String, amountMinorUnits: Int64, limit: DailyLimit) -> Int {
        var score = 0
        if !Card.luhnValid(cardNumber) { score += 60 }
        if CardNetwork.detect(cardNumber) == .unknown { score += 15 }
        if !limit.allows(amountMinorUnits) { score += 25 }
        return min(score, 100)
    }
}
