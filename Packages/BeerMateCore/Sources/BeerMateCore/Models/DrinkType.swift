import Foundation
import SwiftData

@Model
public final class DrinkType {
    @Attribute(.unique) public var id: UUID
    public var name: String
    public var abvPercent: Double
    public var volumeMl: Double
    public var isPreset: Bool
    public var sortOrder: Int

    public init(id: UUID = UUID(), name: String, abvPercent: Double, volumeMl: Double, isPreset: Bool, sortOrder: Int) {
        self.id = id
        self.name = name
        self.abvPercent = abvPercent
        self.volumeMl = volumeMl
        self.isPreset = isPreset
        self.sortOrder = sortOrder
    }
}
