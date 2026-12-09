import XCTest
@testable import Cards

final class CardTests: XCTestCase {
    func testAcceptsAValidVisaTestNumber() {
        XCTAssertTrue(Card.luhnValid("4242424242424242"))
    }

    func testAcceptsNumbersWithSpaces() {
        XCTAssertTrue(Card.luhnValid("4242 4242 4242 4242"))
    }

    func testRejectsANumberThatFailsTheChecksum() {
        XCTAssertFalse(Card.luhnValid("4242424242424241"))
    }

    func testRejectsNonDigitInput() {
        XCTAssertFalse(Card.luhnValid("not-a-card"))
    }

    func testRejectsNumbersThatAreTooShort() {
        XCTAssertFalse(Card.luhnValid("4242"))
    }

    func testShowsOnlyTheLastFourDigits() {
        XCTAssertEqual(Card.mask("4242424242424242"), "•••• 4242")
    }

    func testStripsSpacesBeforeMasking() {
        XCTAssertEqual(Card.mask("4242 4242 4242 1234"), "•••• 1234")
    }

    func testDetectsNetwork() {
        XCTAssertEqual(CardNetwork.detect("4242424242424242"), .visa)
        XCTAssertEqual(CardNetwork.detect("5555555555554444"), .mastercard)
        XCTAssertEqual(CardNetwork.detect("378282246310005"), .amex)
        XCTAssertEqual(CardNetwork.detect("6011111111111117"), .discover)
    }
}
