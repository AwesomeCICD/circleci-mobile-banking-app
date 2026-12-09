import XCTest
@testable import BankingCore

final class MoneyParserTests: XCTestCase {
    func testConvertsDollarsToIntegerCents() throws {
        XCTAssertEqual(try MoneyParser.parseAmount("12.34"), 1234)
    }

    func testRoundsToTheNearestCent() throws {
        XCTAssertEqual(try MoneyParser.parseAmount("0.005"), 1)
    }

    func testHandlesWholeDollars() throws {
        XCTAssertEqual(try MoneyParser.parseAmount("40"), 4000)
    }

    func testThrowsOnNonNumericInput() {
        XCTAssertThrowsError(try MoneyParser.parseAmount("abc")) { error in
            XCTAssertEqual(error as? MoneyError, .invalidAmount("abc"))
        }
    }
}

final class MoneyFormatterTests: XCTestCase {
    func testFormatsCentsAsADollarString() {
        XCTAssertEqual(MoneyFormatter.formatUSD(1234), "$12.34")
    }

    func testAlwaysShowsTwoDecimalPlaces() {
        XCTAssertEqual(MoneyFormatter.formatUSD(4000), "$40.00")
        XCTAssertEqual(MoneyFormatter.formatUSD(5), "$0.05")
    }

    func testRendersNegativeAmountsWithALeadingMinus() {
        XCTAssertEqual(MoneyFormatter.formatUSD(-500), "-$5.00")
    }

    func testRendersAmountWithCurrencyCode() {
        XCTAssertEqual(MoneyFormatter.formatAmount(12500, currency: .usd), "125.00 USD")
        XCTAssertEqual(MoneyFormatter.formatAmount(1200, currency: .jpy), "1200 JPY")
    }
}

final class CurrencyConverterTests: XCTestCase {
    func testAppliesTheRateAndRoundsToCents() throws {
        XCTAssertEqual(try CurrencyConverter.convert(10000, rate: 1.25), 12500)
    }

    func testRoundsFractionalCentsToTheNearestCent() throws {
        XCTAssertEqual(try CurrencyConverter.convert(333, rate: 1.5), 500)
    }

    func testThrowsOnANonPositiveRate() {
        XCTAssertThrowsError(try CurrencyConverter.convert(10000, rate: 0)) { error in
            XCTAssertEqual(error as? MoneyError, .invalidRate(0))
        }
    }

    func testMoneyArithmeticRejectsMixedCurrencies() {
        let usd = Money(minorUnits: 100, currency: .usd)
        let eur = Money(minorUnits: 100, currency: .eur)
        XCTAssertEqual(try usd.adding(usd).minorUnits, 200)
        XCTAssertThrowsError(try usd.adding(eur))
    }
}
