import Foundation
import SwiftData

@Model
public final class DrinkingSession {
    @Attribute(.unique) public var id: UUID
    public var startedAt: Date
    public var endedAt: Date?
    @Relationship(deleteRule: .cascade, inverse: \DrinkLog.session)
    public var logs: [DrinkLog]
    public var updatedAt: Date

    public var isActive: Bool { endedAt == nil }

    public init(
        id: UUID = UUID(),
        startedAt: Date = .now,
        endedAt: Date? = nil,
        logs: [DrinkLog] = [],
        updatedAt: Date = .now
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.logs = logs
        self.updatedAt = updatedAt
    }
}
