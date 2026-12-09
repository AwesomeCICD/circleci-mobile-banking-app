import XCTest
@testable import Limits

final class LimitsTests: XCTestCase {
    func testReturnsTheUnusedPortionOfTheLimit() {
        XCTAssertEqual(Limits.remainingLimit(spent: 3000, limit: 10000), 7000)
    }

    func testNeverGoesNegative() {
        XCTAssertEqual(Limits.remainingLimit(spent: 12000, limit: 10000), 0)
    }

    func testAllowsATransferThatFitsUnderTheLimit() {
        XCTAssertTrue(Limits.withinDailyLimit(5000, spent: 3000, limit: 10000))
    }

    func testAllowsATransferThatExactlyReachesTheLimit() {
        XCTAssertTrue(Limits.withinDailyLimit(7000, spent: 3000, limit: 10000))
    }

    func testRejectsATransferThatExceedsTheLimit() {
        XCTAssertFalse(Limits.withinDailyLimit(8000, spent: 3000, limit: 10000))
    }

    func testRecordingSpendReducesRemaining() {
        var limit = DailyLimit(limitMinorUnits: 10000)
        limit.record(2500)
        XCTAssertEqual(limit.remaining, 7500)
        XCTAssertFalse(limit.allows(8000))
    }

    func testIsExhaustedOnlyOnceNothingRemains() {
        var limit = DailyLimit(limitMinorUnits: 10000, spentMinorUnits: 9999)
        XCTAssertFalse(limit.isExhausted)
        limit.record(1)
        XCTAssertTrue(limit.isExhausted)
        limit.record(500)
        XCTAssertTrue(limit.isExhausted)
    }
}
