import XCTest
import BankingCore
import BillPay
import CustomerProfile
import DisputeManagement
import LoanServicing
import NotificationCenter
import Onboarding
import Payments
import TreasuryOperations

final class ServicingTests: XCTestCase {
    func testThirtyYearMortgagePayment() {
        let principal = Money(minorUnits: 10_000_000, currency: .usd)
        XCTAssertEqual(Amortization.monthlyPayment(principal: principal, annualRate: 0.06, months: 360).minorUnits, 59_955)
        XCTAssertEqual(Amortization.monthlyPayment(principal: principal, annualRate: 0, months: 100).minorUnits, 100_000)
        XCTAssertEqual(Amortization.monthlyInterest(balance: principal, annualRate: 0.06).minorUnits, 50_000)
    }

    func testCashPositionFlagsShortfalls() {
        var sheet = CashPositionSheet()
        sheet.post(Money(minorUnits: 5_000, currency: .usd))
        sheet.post(Money(minorUnits: -7_500, currency: .usd))
        sheet.post(Money(minorUnits: 1_000, currency: .eur))
        XCTAssertEqual(sheet.position(in: .usd).minorUnits, -2_500)
        XCTAssertEqual(sheet.shortfalls, [.usd])
    }

    func testOnboardingProgress() {
        var progress = ApplicationProgress(applicant: CustomerName(given: "Ada", family: "Lovelace"))
        XCTAssertEqual(progress.remaining.count, 5)
        progress.completed = Set(OnboardingStepKind.allCases)
        XCTAssertTrue(progress.isReadyToOpen)
        XCTAssertEqual(progress.fractionComplete, 1)
    }

    func testQuietHoursWrapMidnight() {
        let policy = QuietHoursPolicy()
        XCTAssertTrue(policy.isQuiet(hour: 23))
        XCTAssertTrue(policy.isQuiet(hour: 3))
        XCTAssertFalse(policy.isQuiet(hour: 12))
        XCTAssertTrue(policy.shouldDeliver(hour: 3, urgent: true))
    }

    func testChargebackWindowByNetwork() throws {
        let visa = try Payment.build(amountCents: 10_000, cardNumber: "4242424242424242")
        XCTAssertTrue(ChargebackWindow.isOpen(for: visa, daysSincePosting: 100))
        XCTAssertFalse(ChargebackWindow.isOpen(for: visa, daysSincePosting: 121))
    }

    func testPayeeValidation() {
        XCTAssertTrue(PayeeValidation.validate(name: "City Water", iban: "GB82WEST12345698765432").isEmpty)
        XCTAssertEqual(PayeeValidation.validate(name: " ", iban: "GB00WEST12345698765432").map(\.field), ["name", "iban"])
    }

    func testRedactionKeepsLastFour() {
        XCTAssertEqual(Redaction.mask("GB82WEST12345698765432"), String(repeating: "•", count: 18) + "5432")
        XCTAssertEqual(Redaction.mask("abc"), "•••")
        XCTAssertNil(Redaction.mask(nil as String?))
    }
}
