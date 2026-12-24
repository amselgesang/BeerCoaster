import Foundation
import SwiftData
import Testing
@testable import BeerCoasterCore

struct PresetSeederTests {
    private func seededContext() throws -> ModelContext {
        let context = ModelContext(try SharedStore.makeContainer(inMemory: true))
        PresetSeeder.seedIfNeeded(context: context)
        try context.save()
        return context
    }

    @Test func bothDevicesSeedTheSameIds() throws {
        let watch = try seededContext().fetch(FetchDescriptor<DrinkType>())
        let iphone = try seededContext().fetch(FetchDescriptor<DrinkType>())
        #expect(watch.count == 4)
        #expect(Set(watch.map(\.id)) == Set(iphone.map(\.id)))
    }

    @Test func iphoneEditWinsOverWatchSeededLater() throws {
        let iphone = try seededContext()
        let beer = try #require(try iphone.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Beer" })
        beer.volumeMl = 330
        beer.updatedAt = .now
        try iphone.save()

        let watch = try seededContext()
        var state = try SyncApplicator.loadState(from: watch)
        SyncMerge.apply(try SyncApplicator.buildIphoneSnapshot(from: iphone), to: &state, localRole: .watch)

        #expect(state.drinkTypes.count == 4)
        #expect(state.drinkTypes[beer.id]?.volumeMl == 330)
    }
}
