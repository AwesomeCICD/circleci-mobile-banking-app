import XCTest
@testable import Payments

final class PaymentTests: XCTestCase {
    func testAssemblesAmountFeeTotalAndMaskedCard() throws {
        let payment = try Payment.build(amountCents: 10000, cardNumber: "4242424242424242")
        XCTAssertEqual(payment.amountCents, 10000)
        XCTAssertEqual(payment.feeCents, 320)
        XCTAssertEqual(payment.totalCents, 10320)
        XCTAssertEqual(payment.card, "•••• 4242")
        XCTAssertEqual(payment.network, .visa)
    }

    func testThrowsOnAnInvalidCardNumber() {
        XCTAssertThrowsError(try Payment.build(amountCents: 10000, cardNumber: "4242424242424241")) { error in
            XCTAssertEqual(error as? PaymentError, .invalidCardNumber)
        }
    }

    func testRendersAHumanReadableSummaryLine() throws {
        let payment = try Payment.build(amountCents: 10000, cardNumber: "4242424242424242")
        XCTAssertEqual(payment.summary, "•••• 4242 — $103.20 (incl. $3.20 fee)")
    }
}
