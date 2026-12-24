import Testing
import SwiftData
import Foundation
import BeerCoasterCore
@testable import BeerCoaster_Watch_App

@MainActor
struct NightStoreTests {
    private func makeStore(profile: UserProfile? = nil) throws -> (NightStore, ModelContext) {
        let schema = Schema([UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: config)
        let context = ModelContext(container)
        PresetSeeder.seedIfNeeded(context: context)
        if let profile {
            context.insert(profile)
        }
        try context.save()
        let store = NightStore(context: context)
        return (store, context)
    }

    @Test func seedsFourPresets() throws {
        let (_, context) = try makeStore()
        let types = try context.fetch(FetchDescriptor<DrinkType>())
        #expect(types.count == 4)
    }

    @Test func doesNotSeedWhenOnlyDeletedTypesExist() throws {
        let schema = Schema([UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: config)
        let context = ModelContext(container)
        context.insert(
            DrinkType(
                name: "Deleted",
                abvPercent: 5,
                volumeMl: 500,
                isPreset: false,
                sortOrder: 0,
                deletedAt: .now
            )
        )

        PresetSeeder.seedIfNeeded(context: context)

        let types = try context.fetch(FetchDescriptor<DrinkType>())
        #expect(types.filter { $0.deletedAt == nil }.isEmpty)
        #expect(types.count == 1)
    }

    @Test func doesNotSeedWhenLiveTypeExists() throws {
        let schema = Schema([UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: config)
        let context = ModelContext(container)
        context.insert(
            DrinkType(
                name: "Custom",
                abvPercent: 4,
                volumeMl: 330,
                isPreset: false,
                sortOrder: 0
            )
        )

        PresetSeeder.seedIfNeeded(context: context)

        let types = try context.fetch(FetchDescriptor<DrinkType>())
        #expect(types.count == 1)
    }

    @Test func firstLogStartsSession() throws {
        let (store, context) = try makeStore()
        let beer = try context.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Beer" }!
        store.log(drink: beer, at: Date(timeIntervalSince1970: 1_000))
        #expect(store.activeSession() != nil)
        #expect(store.tonightDrinkCount == 1)
        #expect(abs(store.tonightAlcoholGrams - 19.725) < 0.001)
    }

    @Test func logUpdatesExistingSessionTimestamp() throws {
        let (store, context) = try makeStore()
        let beer = try context.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Beer" }!
        store.log(drink: beer)
        let session = store.activeSession()!
        session.updatedAt = .distantPast

        store.log(drink: beer)

        #expect(session.updatedAt > .distantPast)
    }

    @Test func logNotifiesChange() throws {
        let (store, context) = try makeStore()
        let beer = try context.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Beer" }!
        var changeCount = 0
        store.onChange = { changeCount += 1 }

        store.log(drink: beer)

        #expect(changeCount == 1)
    }

    @Test func softDrinkAddsZeroGrams() throws {
        let (store, context) = try makeStore()
        let soft = try context.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Soft drink" }!
        store.log(drink: soft)
        #expect(store.tonightAlcoholGrams == 0)
        #expect(store.tonightDrinkCount == 1)
    }

    @Test func undoRemovesLastLog() throws {
        let (store, context) = try makeStore()
        let beer = try context.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Beer" }!
        store.log(drink: beer)
        store.undoLastLog()
        #expect(store.tonightDrinkCount == 0)
    }

    @Test func undoUpdatesSessionTimestamp() throws {
        let (store, context) = try makeStore()
        let beer = try context.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Beer" }!
        store.log(drink: beer)
        let session = store.activeSession()!
        session.updatedAt = .distantPast

        store.undoLastLog()

        #expect(session.updatedAt > .distantPast)
    }

    @Test func undoRecordsDeletedLogAndNotifiesChange() throws {
        let (store, context) = try makeStore()
        let beer = try context.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Beer" }!
        store.log(drink: beer)
        let deletedId = store.activeSession()!.logs.first!.id
        var recordedId: UUID?
        var changeCount = 0
        store.onDeleteDrinkLog = { recordedId = $0 }
        store.onChange = { changeCount += 1 }

        store.undoLastLog()

        #expect(recordedId == deletedId)
        #expect(changeCount == 1)
    }

    @Test func endNightClearsActiveSession() throws {
        let (store, context) = try makeStore()
        let beer = try context.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Beer" }!
        store.log(drink: beer)
        let session = store.activeSession()!
        session.updatedAt = .distantPast
        store.endNight()
        #expect(store.activeSession() == nil)
        #expect(session.updatedAt > .distantPast)
    }

    @Test func endNightNotifiesChange() throws {
        let (store, context) = try makeStore()
        let beer = try context.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Beer" }!
        store.log(drink: beer)
        var changeCount = 0
        store.onChange = { changeCount += 1 }

        store.endNight()

        #expect(changeCount == 1)
    }

    @Test func currentEstimateAggregatesSessionEliminationOnce() throws {
        let profile = UserProfile(bodyWeightKg: 70, sex: .male)
        let (store, context) = try makeStore(profile: profile)
        let beer = try context.fetch(FetchDescriptor<DrinkType>()).first { $0.name == "Beer" }!
        let t = Date(timeIntervalSince1970: 1_000_000)
        for _ in 0..<5 {
            store.log(drink: beer, at: t)
        }
        let estimate = store.currentEstimate(at: t.addingTimeInterval(3 * 3600))
        #expect(estimate > 0.01)
        #expect(abs(estimate - 0.162) < 0.01)
    }

    @Test func softDrinkFirstDoesNotHideLaterBeer() throws {
        let (store, context) = try makeStore(profile: UserProfile(bodyWeightKg: 70, sex: .male))
        let types = try context.fetch(FetchDescriptor<DrinkType>())
        let soft = try #require(types.first { $0.name == "Soft drink" })
        let beer = try #require(types.first { $0.name == "Beer" })
        let t = Date(timeIntervalSince1970: 1_000_000)
        store.log(drink: soft, at: t)
        store.log(drink: beer, at: t.addingTimeInterval(3 * 3600))

        #expect(abs(store.currentEstimate(at: t.addingTimeInterval(3 * 3600)) - 0.0414) < 0.001)
    }

    @Test func statusOffersTheLastDrinkAgain() throws {
        let (store, context) = try makeStore(profile: UserProfile(bodyWeightKg: 70, sex: .male))
        let types = try context.fetch(FetchDescriptor<DrinkType>())
        let beer = try #require(types.first { $0.name == "Beer" })
        let wine = try #require(types.first { $0.name == "Wine" })
        let t = Date(timeIntervalSince1970: 1_000_000)
        #expect(store.status(at: t, drinkTypes: types) == nil)

        store.log(drink: beer, at: t)
        store.log(drink: wine, at: t.addingTimeInterval(60))
        #expect(store.status(at: t.addingTimeInterval(60), drinkTypes: types)?.lastDrink?.id == wine.id)

        wine.deletedAt = t
        #expect(store.status(at: t.addingTimeInterval(60), drinkTypes: types)?.lastDrink == nil)
    }

    @Test func statusIsNilAgainAfterUndoingTheOnlyDrink() throws {
        let (store, context) = try makeStore(profile: UserProfile(bodyWeightKg: 70, sex: .male))
        let types = try context.fetch(FetchDescriptor<DrinkType>())
        store.log(drink: try #require(types.first))
        store.undoLastLog()
        #expect(store.status(at: .now, drinkTypes: types) == nil)
    }
}
