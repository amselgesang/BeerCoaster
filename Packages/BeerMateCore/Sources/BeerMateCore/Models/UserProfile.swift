import Foundation
import SwiftData

@Model
public final class UserProfile {
    public var bodyWeightKg: Double
    public var sexRaw: String
    public var disclaimerAcceptedAt: Date?

    public var sex: Sex {
        get { Sex(rawValue: sexRaw) ?? .male }
        set { sexRaw = newValue.rawValue }
    }

    public init(bodyWeightKg: Double, sex: Sex, disclaimerAcceptedAt: Date? = nil) {
        self.bodyWeightKg = bodyWeightKg
        self.sexRaw = sex.rawValue
        self.disclaimerAcceptedAt = disclaimerAcceptedAt
    }
}
