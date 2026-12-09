// Bill-pay payee checks before the first payment is scheduled.

import Foundation
import BankingCore
import IBAN

public enum PayeeValidation {
    public static func validate(name: String, iban: String) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            issues.append(ValidationIssue(field: "name", message: "must not be empty"))
        }
        if !IBAN.isStructurallyValid(iban) || !IBAN.hasValidChecksum(iban) {
            issues.append(ValidationIssue(field: "iban", message: "is not a valid IBAN"))
        }
        return issues
    }
}
