// Audit-trail and export vocabulary shared by the domain-model record types.

/// One field that differs between two versions of a record.
public struct FieldChange: Hashable, Codable, Sendable, CustomStringConvertible {
    public var field: String
    public var oldValue: String
    public var newValue: String

    public init(field: String, oldValue: String, newValue: String) {
        self.field = field
        self.oldValue = oldValue
        self.newValue = newValue
    }

    public var description: String { "\(field): \(oldValue) -> \(newValue)" }
}

/// Implemented by record types that keep an audit trail of edits.
public protocol Auditable {
    func changes(from previous: Self) -> [FieldChange]
}

/// Implemented by record types that can be shared with support staff without exposing
/// customer data.
public protocol Redactable {
    func redacted() -> Self
}

public enum Redaction {
    /// Keeps the last four characters and masks the rest, so "GB82WEST12345698765432"
    /// becomes "••••••••••••••••••5432".
    public static func mask(_ value: String, keepingLast visible: Int = 4) -> String {
        guard value.count > visible else { return String(repeating: "•", count: value.count) }
        return String(repeating: "•", count: value.count - visible) + value.suffix(visible)
    }

    public static func mask(_ value: String?) -> String? {
        value.map { mask($0) }
    }

    public static func mask(_ values: [String]) -> [String] {
        values.map { mask($0) }
    }
}
