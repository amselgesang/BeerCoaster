import Foundation

extension DrinkType {
    /// Name to show in the UI. Untouched presets follow the device language; drinks that were
    /// added or renamed by the user are shown exactly as typed.
    public var displayName: String {
        guard isPreset else { return name }
        return PresetName.localized(name) ?? name
    }

    /// Name for use inside a sentence, such as "Another beer".
    public var inlineName: String {
        guard isPreset, let localized = PresetName.localized(name) else { return name }
        return localized.lowercased()
    }
}

/// Presets are stored under their English name, so sync and older stores stay unchanged.
enum PresetName {
    static func localized(_ storedName: String) -> String? {
        switch storedName {
        case "Beer": return String(localized: "Beer", bundle: .module)
        case "Wine": return String(localized: "Wine", bundle: .module)
        case "Shot": return String(localized: "Shot", bundle: .module)
        case "Soft drink": return String(localized: "Soft drink", bundle: .module)
        default: return nil
        }
    }
}
