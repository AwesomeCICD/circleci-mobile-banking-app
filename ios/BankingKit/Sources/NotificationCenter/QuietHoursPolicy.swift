// Quiet hours: non-urgent alerts are held between `start` and `end` (local hour, 0-23).

public struct QuietHoursPolicy: Hashable, Codable, Sendable {
    public var start: Int
    public var end: Int

    public init(start: Int = 22, end: Int = 7) {
        self.start = start
        self.end = end
    }

    public func isQuiet(hour: Int) -> Bool {
        start <= end ? (hour >= start && hour < end) : (hour >= start || hour < end)
    }

    public func shouldDeliver(hour: Int, urgent: Bool) -> Bool {
        urgent || !isQuiet(hour: hour)
    }
}
