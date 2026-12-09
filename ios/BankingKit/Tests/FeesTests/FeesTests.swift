import XCTest
@testable import Fees

final class FeesTests: XCTestCase {
    func testAppliesPercentagePlusFlatFee() {
        XCTAssertEqual(Fees.cardFeeCents(10000), 320)
    }

    func testIsJustTheFlatFeeOnAZeroAmount() {
        XCTAssertEqual(Fees.cardFeeCents(0), 30)
    }

    func testRoundsThePercentageComponentToTheNearestCent() {
        XCTAssertEqual(Fees.cardFeeCents(105), 33)
    }

    func testAddsTheFeeToTheAmount() {
        XCTAssertEqual(Fees.totalWithFee(10000), 10320)
    }

    func testCustomSchedule() {
        let wire = FeeSchedule(basisPoints: 0, flatMinorUnits: 2500)
        XCTAssertEqual(wire.fee(for: 1_000_000), 2500)
    }
}
