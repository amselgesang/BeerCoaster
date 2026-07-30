import Foundation
import SwiftData

@Model
public final class DrinkLog {
    @Attribute(.unique) public var id: UUID
    public var loggedAt: Date
    public var alcoholGrams: Double
    public var drinkTypeId: UUID
    public var session: DrinkingSession?
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        loggedAt: Date = .now,
        alcoholGrams: Double,
        drinkTypeId: UUID,
        session: DrinkingSession? = nil,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.loggedAt = loggedAt
        self.alcoholGrams = alcoholGrams
        self.drinkTypeId = drinkTypeId
        self.session = session
        self.updatedAt = updatedAt
    }
}
