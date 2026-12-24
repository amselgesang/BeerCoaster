import Foundation
import SwiftData

/// Seeds the default drink presets on both the Watch and the iPhone.
///
/// IDs are fixed so both devices create the same rows and sync matches them up. `updatedAt`
/// is the epoch so a seeded row never looks newer than an edit or delete made on the iPhone.
public enum PresetSeeder {
    static let seededAt = Date(timeIntervalSince1970: 0)

    static let presets: [(id: UUID, name: String, abvPercent: Double, volumeMl: Double)] = [
        (UUID(uuidString: "BEE2C0A5-0000-4000-8000-000000000001")!, "Beer", 5, 500),
        (UUID(uuidString: "BEE2C0A5-0000-4000-8000-000000000002")!, "Wine", 12, 150),
        (UUID(uuidString: "BEE2C0A5-0000-4000-8000-000000000003")!, "Shot", 40, 40),
        (UUID(uuidString: "BEE2C0A5-0000-4000-8000-000000000004")!, "Soft drink", 0, 330),
    ]

    public static func seedIfNeeded(context: ModelContext) {
        // Seed only a truly empty store. Tombstones mean the user deleted the catalog on purpose.
        // If the store cannot be read, do not guess that it is empty.
        guard let existing = try? context.fetch(FetchDescriptor<DrinkType>()), existing.isEmpty else { return }
        for (order, preset) in presets.enumerated() {
            context.insert(
                DrinkType(
                    id: preset.id,
                    name: preset.name,
                    abvPercent: preset.abvPercent,
                    volumeMl: preset.volumeMl,
                    isPreset: true,
                    sortOrder: order,
                    updatedAt: seededAt
                )
            )
        }
    }
}
