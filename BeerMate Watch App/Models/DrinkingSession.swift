import Foundation
import SwiftData

@Model
final class DrinkingSession {
    @Attribute(.unique) var id: UUID
    var startedAt: Date
    var endedAt: Date?
    @Relationship(deleteRule: .cascade, inverse: \DrinkLog.session)
    var logs: [DrinkLog]

    var isActive: Bool { endedAt == nil }

    init(id: UUID = UUID(), startedAt: Date = .now, endedAt: Date? = nil, logs: [DrinkLog] = []) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.logs = logs
    }
}
