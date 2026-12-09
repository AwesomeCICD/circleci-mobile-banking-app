// Shared validation vocabulary used by every domain model in BankingKit.

public struct ValidationIssue: Hashable, Codable, Sendable, CustomStringConvertible {
    public enum Severity: String, Codable, Sendable, Comparable {
        case warning, error

        public static func < (lhs: Severity, rhs: Severity) -> Bool {
            lhs == .warning && rhs == .error
        }
    }

    public var field: String
    public var message: String
    public var severity: Severity

    public init(field: String, message: String, severity: Severity = .error) {
        self.field = field
        self.message = message
        self.severity = severity
    }

    public var description: String { "\(severity.rawValue): \(field) \(message)" }
}

/// Implemented by every record type that can be checked before it is persisted or sent.
public protocol Validatable {
    func validate() -> [ValidationIssue]
}

extension Validatable {
    public var isValid: Bool { !validate().contains { $0.severity == .error } }
}

/// Implemented by every record type that can be exported to a CSV statement.
public protocol CSVRepresentable {
    static var csvHeader: [String] { get }
    var csvRow: [String] { get }
}
