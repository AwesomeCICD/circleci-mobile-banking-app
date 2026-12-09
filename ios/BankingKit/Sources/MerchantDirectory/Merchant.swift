// Merchant lookup by ISO 18245 merchant category code.

import BankingCore
import Cards

public struct MerchantCategory: Hashable, Codable, Sendable {
    public var code: Int
    public var label: String

    public static let groceries = MerchantCategory(code: 5411, label: "Grocery stores")
    public static let fuel = MerchantCategory(code: 5541, label: "Service stations")
    public static let restaurants = MerchantCategory(code: 5812, label: "Restaurants")

    public static func lookup(_ code: Int) -> MerchantCategory {
        [groceries, fuel, restaurants].first { $0.code == code } ?? MerchantCategory(code: code, label: "Other")
    }
}
