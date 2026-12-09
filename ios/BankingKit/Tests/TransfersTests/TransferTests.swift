import XCTest
import Limits
@testable import Transfers

final class TransferTests: XCTestCase {
    private let iban = "GB82 WEST 1234 5698 7654 32"
    private let limit = DailyLimit(limitMinorUnits: 10000, spentMinorUnits: 3000)

    func testBuildsAValidatedTransferWithAFormattedIBAN() throws {
        let transfer = try Transfer.build(toIban: iban, amountCents: 5000, currency: .usd, limit: limit)
        XCTAssertEqual(transfer, Transfer(toIban: "GB82 WEST 1234 5698 7654 32", amountCents: 5000, currency: .usd))
    }

    func testThrowsOnAnInvalidDestinationIBAN() {
        XCTAssertThrowsError(try Transfer.build(toIban: "GB82", amountCents: 5000, currency: .usd, limit: limit)) { error in
            XCTAssertEqual(error as? TransferError, .invalidDestinationIBAN)
        }
    }

    func testThrowsWhenTheDailyLimitIsExceeded() {
        XCTAssertThrowsError(try Transfer.build(toIban: iban, amountCents: 8000, currency: .usd, limit: limit)) { error in
            XCTAssertEqual(error as? TransferError, .dailyLimitExceeded(remaining: 7000))
        }
    }

    func testRendersAHumanReadableSummaryLine() throws {
        let transfer = try Transfer.build(toIban: iban, amountCents: 5000, currency: .usd, limit: limit)
        XCTAssertEqual(transfer.summary, "50.00 USD → GB82 WEST 1234 5698 7654 32")
    }
}
