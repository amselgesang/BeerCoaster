import Foundation
import SwiftData

@Model
final class DrinkType {
    @Attribute(.unique) var id: UUID
    var name: String
    var abvPercent: Double
    var volumeMl: Double
    var isPreset: Bool
    var sortOrder: Int

    init(id: UUID = UUID(), name: String, abvPercent: Double, volumeMl: Double, isPreset: Bool, sortOrder: Int) {
        self.id = id
        self.name = name
        self.abvPercent = abvPercent
        self.volumeMl = volumeMl
        self.isPreset = isPreset
        self.sortOrder = sortOrder
    }
}
