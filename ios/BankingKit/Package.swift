// swift-tools-version: 6.0
//
// BankingKit: native domain logic for the mobile banking shell.
//
// The first group of targets mirrors the React Native miniapps' `src/lib` helpers
// (currency, IBAN, cards, fees, limits, payments, transfers). The domain-model targets
// below them hold the record types, validators and statement formatters; their
// `Generated/` sources come from `scripts/generate-bankingkit.py`.

import PackageDescription

let allLibraries = [
    "BankingCore", "IBAN", "Cards", "Fees", "Limits", "Payments", "Transfers",
    "AccountLedger", "StatementEngine", "ProductCatalog", "RiskScoring",
    "ComplianceReporting", "CustomerProfile", "MerchantDirectory", "RewardsEngine",
    "LoanServicing", "TreasuryOperations", "Onboarding", "NotificationCenter",
    "DisputeManagement", "BillPay",
]

let package = Package(
    name: "BankingKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "BankingKit", targets: allLibraries),
    ] + allLibraries.map { .library(name: $0, targets: [$0]) },
    targets: [
        // Miniapp parity layer.
        .target(name: "BankingCore"),
        .target(name: "IBAN"),
        .target(name: "Cards"),
        .target(name: "Fees", dependencies: ["BankingCore"]),
        .target(name: "Limits"),
        .target(name: "Payments", dependencies: ["BankingCore", "Cards", "Fees"]),
        .target(name: "Transfers", dependencies: ["BankingCore", "IBAN", "Limits"]),

        // Domain models.
        .target(name: "AccountLedger", dependencies: ["BankingCore"]),
        .target(name: "StatementEngine", dependencies: ["BankingCore", "AccountLedger"]),
        .target(name: "ProductCatalog", dependencies: ["BankingCore", "Fees"]),
        .target(name: "RiskScoring", dependencies: ["BankingCore", "Cards", "Limits"]),
        .target(name: "ComplianceReporting", dependencies: ["BankingCore", "IBAN", "AccountLedger"]),
        .target(name: "CustomerProfile", dependencies: ["BankingCore"]),
        .target(name: "MerchantDirectory", dependencies: ["BankingCore", "Cards"]),
        .target(name: "RewardsEngine", dependencies: ["BankingCore", "Payments"]),
        .target(name: "LoanServicing", dependencies: ["BankingCore", "Payments"]),
        .target(name: "TreasuryOperations", dependencies: ["BankingCore", "Transfers"]),
        .target(name: "Onboarding", dependencies: ["BankingCore", "CustomerProfile"]),
        .target(name: "NotificationCenter", dependencies: ["BankingCore"]),
        .target(name: "DisputeManagement", dependencies: ["BankingCore", "Cards", "Payments"]),
        .target(name: "BillPay", dependencies: ["BankingCore", "Payments", "IBAN"]),

        // Tests.
        .testTarget(name: "BankingCoreTests", dependencies: ["BankingCore"]),
        .testTarget(name: "IBANTests", dependencies: ["IBAN"]),
        .testTarget(name: "CardsTests", dependencies: ["Cards"]),
        .testTarget(name: "FeesTests", dependencies: ["Fees"]),
        .testTarget(name: "LimitsTests", dependencies: ["Limits"]),
        .testTarget(name: "PaymentsTests", dependencies: ["Payments"]),
        .testTarget(name: "TransfersTests", dependencies: ["Transfers", "Limits"]),
        .testTarget(
            name: "DomainModelTests",
            dependencies: [
                "BankingCore", "AccountLedger", "StatementEngine", "ProductCatalog", "RiskScoring",
                "ComplianceReporting", "CustomerProfile", "MerchantDirectory", "RewardsEngine",
                "LoanServicing", "TreasuryOperations", "Onboarding", "NotificationCenter",
                "DisputeManagement", "BillPay", "Cards", "Payments", "IBAN",
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)
