import Foundation

public enum Sex: String, Codable, CaseIterable, Identifiable {
    case male
    case female

    public var id: String { rawValue }

    public var distributionRatio: Double {
        switch self {
        case .male: return 0.68
        case .female: return 0.55
        }
    }

    public var displayName: String {
        switch self {
        case .male: return String(localized: "Male", bundle: .module)
        case .female: return String(localized: "Female", bundle: .module)
        }
    }
}
