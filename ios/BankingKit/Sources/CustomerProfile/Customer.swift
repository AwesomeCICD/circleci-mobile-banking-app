// Customer identity as shown in the profile screen.

import BankingCore

public struct CustomerName: Hashable, Codable, Sendable {
    public var given: String
    public var family: String

    public init(given: String, family: String) {
        self.given = given
        self.family = family
    }

    public var displayName: String { "\(given) \(family)".trimmingCharacters(in: .whitespaces) }
    public var initials: String { [given.first, family.first].compactMap { $0 }.map(String.init).joined() }
}
