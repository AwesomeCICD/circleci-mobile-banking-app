// Pre-submission screening for outbound cross-border transfers.

import AccountLedger
import BankingCore
import IBAN

public enum TransferScreening {
    /// Amounts at or above this threshold (in USD minor units) need an extra report.
    public static let reportingThresholdMinorUnits: Int64 = 1_000_000

    public static func issues(destination: String, amount: Money) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        if !IBAN.hasValidChecksum(destination) {
            issues.append(ValidationIssue(field: "destination", message: "fails IBAN checksum"))
        }
        if amount.currency == .usd && amount.minorUnits >= reportingThresholdMinorUnits {
            issues.append(ValidationIssue(field: "amount", message: "requires a large-transfer report", severity: .warning))
        }
        return issues
    }
}
