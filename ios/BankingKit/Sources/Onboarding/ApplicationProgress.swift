// Account-opening checklist shown during onboarding.

import BankingCore
import CustomerProfile

public enum OnboardingStepKind: String, CaseIterable, Codable, Sendable {
    case identity, address, funding, disclosures, signature
}

public struct ApplicationProgress: Hashable, Sendable {
    public var applicant: CustomerName
    public var completed: Set<OnboardingStepKind>

    public init(applicant: CustomerName, completed: Set<OnboardingStepKind> = []) {
        self.applicant = applicant
        self.completed = completed
    }

    public var remaining: [OnboardingStepKind] { OnboardingStepKind.allCases.filter { !completed.contains($0) } }
    public var fractionComplete: Double { Double(completed.count) / Double(OnboardingStepKind.allCases.count) }
    public var isReadyToOpen: Bool { remaining.isEmpty }
}
