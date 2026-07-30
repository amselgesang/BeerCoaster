import Testing
import SwiftData
import Foundation
@testable import BeerMateCore

@MainActor
struct SharedStoreMigrationTests {
    private func makeInMemoryContext() throws -> ModelContext {
        let container = try ModelContainer(
            for: SharedStore.schema,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return ModelContext(container)
    }

    @Test func appGroupIdMatchesExpectedIdentifier() {
        #expect(SharedStore.appGroupId == "group.eu.tamascom.concepts.BeerMate")
    }

    @Test func makeContainerInMemoryStartsEmpty() throws {
        let container = try SharedStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        #expect(try context.fetch(FetchDescriptor<DrinkType>()).isEmpty)
    }

    @Test func copyAllCopiesDrinkTypeIntoEmptyShared() throws {
        let legacy = try makeInMemoryContext()
        let shared = try makeInMemoryContext()

        legacy.insert(DrinkType(name: "Lager", abvPercent: 5, volumeMl: 500, isPreset: true, sortOrder: 0))
        try legacy.save()

        try MigrationCopy.copyAll(from: legacy, to: shared)
        try shared.save()

        let sharedTypes = try shared.fetch(FetchDescriptor<DrinkType>())
        #expect(sharedTypes.count == 1)
        #expect(sharedTypes.first?.name == "Lager")
    }

    @Test func copyAllIsIdempotentAcrossRepeatedRuns() throws {
        let legacy = try makeInMemoryContext()
        let shared = try makeInMemoryContext()

        legacy.insert(DrinkType(name: "Lager", abvPercent: 5, volumeMl: 500, isPreset: true, sortOrder: 0))
        try legacy.save()

        try MigrationCopy.copyAll(from: legacy, to: shared)
        try shared.save()
        // Running the copy again (e.g. a second launch before the flag lands) must not duplicate rows.
        try MigrationCopy.copyAll(from: legacy, to: shared)
        try shared.save()

        let sharedTypes = try shared.fetch(FetchDescriptor<DrinkType>())
        #expect(sharedTypes.count == 1)
    }

    @Test func copyAllPreservesDrinkTypeIds() throws {
        let legacy = try makeInMemoryContext()
        let shared = try makeInMemoryContext()

        let type = DrinkType(name: "Wine", abvPercent: 12, volumeMl: 150, isPreset: true, sortOrder: 1)
        legacy.insert(type)
        try legacy.save()

        try MigrationCopy.copyAll(from: legacy, to: shared)
        try shared.save()

        let sharedTypes = try shared.fetch(FetchDescriptor<DrinkType>())
        #expect(sharedTypes.first?.id == type.id)
    }

    @Test func copyAllCopiesUserProfileOnlyOnce() throws {
        let legacy = try makeInMemoryContext()
        let shared = try makeInMemoryContext()

        legacy.insert(UserProfile(bodyWeightKg: 80, sex: .male, disclaimerAcceptedAt: .now))
        try legacy.save()

        try MigrationCopy.copyAll(from: legacy, to: shared)
        try shared.save()
        try MigrationCopy.copyAll(from: legacy, to: shared)
        try shared.save()

        let profiles = try shared.fetch(FetchDescriptor<UserProfile>())
        #expect(profiles.count == 1)
        #expect(profiles.first?.bodyWeightKg == 80)
    }

    @Test func copyAllRelinksDrinkLogToCopiedSession() throws {
        let legacy = try makeInMemoryContext()
        let shared = try makeInMemoryContext()

        let session = DrinkingSession(startedAt: Date(timeIntervalSince1970: 1_000))
        let drinkTypeId = UUID()
        let log = DrinkLog(loggedAt: Date(timeIntervalSince1970: 1_100), alcoholGrams: 12.3, drinkTypeId: drinkTypeId, session: session)
        legacy.insert(session)
        legacy.insert(log)
        try legacy.save()

        try MigrationCopy.copyAll(from: legacy, to: shared)
        try shared.save()

        let sharedSessions = try shared.fetch(FetchDescriptor<DrinkingSession>())
        let sharedLogs = try shared.fetch(FetchDescriptor<DrinkLog>())
        #expect(sharedSessions.count == 1)
        #expect(sharedLogs.count == 1)
        #expect(sharedLogs.first?.id == log.id)
        #expect(sharedLogs.first?.session?.id == session.id)
        #expect(sharedSessions.first?.id == session.id)
    }

    @Test func copyAllHandlesEmptyLegacyStoreAsNoOp() throws {
        let legacy = try makeInMemoryContext()
        let shared = try makeInMemoryContext()

        try MigrationCopy.copyAll(from: legacy, to: shared)
        try shared.save()

        #expect(try shared.fetch(FetchDescriptor<DrinkType>()).isEmpty)
        #expect(try shared.fetch(FetchDescriptor<UserProfile>()).isEmpty)
        #expect(try shared.fetch(FetchDescriptor<DrinkingSession>()).isEmpty)
        #expect(try shared.fetch(FetchDescriptor<DrinkLog>()).isEmpty)
    }
}
