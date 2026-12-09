// ISO 4217 currency codes supported by the banking shell.

public enum CurrencyCode: String, Codable, CaseIterable, Sendable {
    case usd = "USD"
    case eur = "EUR"
    case gbp = "GBP"
    case chf = "CHF"
    case jpy = "JPY"
    case cad = "CAD"
    case aud = "AUD"
    case sek = "SEK"

    /// Number of minor-unit digits (JPY has none).
    public var minorUnitDigits: Int {
        switch self {
        case .jpy: return 0
        default: return 2
        }
    }

    public var symbol: String {
        switch self {
        case .usd, .cad, .aud: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        case .chf: return "CHF "
        case .jpy: return "¥"
        case .sek: return "kr "
        }
    }
}
