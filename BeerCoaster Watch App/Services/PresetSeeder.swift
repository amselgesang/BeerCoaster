import Foundation
import SwiftData
import BeerCoasterCore

enum PresetSeeder {
    static func seedIfNeeded(context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<DrinkType>())) ?? []
        // Seed only on a truly empty store. Tombstones mean iPhone already owns the catalog —
        // reseeding would invent duplicate preset IDs after a full soft-delete.
        guard existing.isEmpty else { return }
        let updatedAt = Date.now
        let presets: [(String, Double, Double, Int)] = [
            ("Beer", 5, 500, 0),
            ("Wine", 12, 150, 1),
            ("Shot", 40, 40, 2),
            ("Soft drink", 0, 330, 3),
        ]
        for (name, abv, ml, order) in presets {
            context.insert(
                DrinkType(
                    name: name,
                    abvPercent: abv,
                    volumeMl: ml,
                    isPreset: true,
                    sortOrder: order,
                    updatedAt: updatedAt
                )
            )
        }
    }
}
