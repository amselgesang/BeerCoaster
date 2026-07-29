import Foundation

enum Sex: String, Codable, CaseIterable, Identifiable {
    case male
    case female

    var id: String { rawValue }

    var distributionRatio: Double {
        switch self {
        case .male: return 0.68
        case .female: return 0.55
        }
    }

    var displayName: String {
        switch self {
        case .male: return "Male"
        case .female: return "Female"
        }
    }
}
