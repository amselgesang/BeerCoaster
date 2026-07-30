import Testing
import SwiftData
import Foundation
import BeerMateCore
@testable import BeerMate_Watch_App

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
}
