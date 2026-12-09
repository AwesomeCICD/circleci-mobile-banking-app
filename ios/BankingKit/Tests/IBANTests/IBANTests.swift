import XCTest
@testable import IBAN

final class IBANTests: XCTestCase {
    func testStripsSpacesAndUppercases() {
        XCTAssertEqual(IBAN.normalize("gb82 west 1234 5698 7654 32"), "GB82WEST12345698765432")
    }

    func testAcceptsAWellFormedIBAN() {
        XCTAssertTrue(IBAN.isStructurallyValid("GB82 WEST 1234 5698 7654 32"))
        XCTAssertNotNil(IBAN("GB82 WEST 1234 5698 7654 32"))
    }

    func testRejectsAnIBANThatIsTooShort() {
        XCTAssertFalse(IBAN.isStructurallyValid("GB82"))
    }

    func testRejectsAnIBANWithoutACountryPrefix() {
        XCTAssertFalse(IBAN.isStructurallyValid("1234567890123456"))
    }

    func testGroupsDigitsIntoBlocksOfFour() {
        XCTAssertEqual(IBAN.format("GB82WEST12345698765432"), "GB82 WEST 1234 5698 7654 32")
    }

    func testMod97Checksum() {
        XCTAssertTrue(IBAN.hasValidChecksum("GB82 WEST 1234 5698 7654 32"))
        XCTAssertTrue(IBAN.hasValidChecksum("DE89 3704 0044 0532 0130 00"))
        XCTAssertFalse(IBAN.hasValidChecksum("GB83 WEST 1234 5698 7654 32"))
    }

    func testComponents() throws {
        let iban = try XCTUnwrap(IBAN("DE89370400440532013000"))
        XCTAssertEqual(iban.countryCode, "DE")
        XCTAssertEqual(iban.checkDigits, "89")
        XCTAssertEqual(iban.bban, "370400440532013000")
        XCTAssertEqual(iban.description, "DE89 3704 0044 0532 0130 00")
    }
}
