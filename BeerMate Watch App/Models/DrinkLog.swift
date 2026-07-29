import Foundation
import SwiftData

@Model
final class DrinkLog {
    @Attribute(.unique) var id: UUID
    var loggedAt: Date
    var alcoholGrams: Double
    var drinkTypeId: UUID
    var session: DrinkingSession?

    init(id: UUID = UUID(), loggedAt: Date = .now, alcoholGrams: Double, drinkTypeId: UUID, session: DrinkingSession? = nil) {
        self.id = id
        self.loggedAt = loggedAt
        self.alcoholGrams = alcoholGrams
        self.drinkTypeId = drinkTypeId
        self.session = session
    }
}
