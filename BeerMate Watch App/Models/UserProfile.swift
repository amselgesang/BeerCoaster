import Foundation
import SwiftData

@Model
final class UserProfile {
    var bodyWeightKg: Double
    var sexRaw: String
    var disclaimerAcceptedAt: Date?

    var sex: Sex {
        get { Sex(rawValue: sexRaw) ?? .male }
        set { sexRaw = newValue.rawValue }
    }

    init(bodyWeightKg: Double, sex: Sex, disclaimerAcceptedAt: Date? = nil) {
        self.bodyWeightKg = bodyWeightKg
        self.sexRaw = sex.rawValue
        self.disclaimerAcceptedAt = disclaimerAcceptedAt
    }
}
