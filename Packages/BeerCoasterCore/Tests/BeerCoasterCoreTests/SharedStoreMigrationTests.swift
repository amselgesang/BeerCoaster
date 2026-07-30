import Testing
import SwiftData
import Foundation
@testable import BeerCoasterCore

private struct StubLegacyOpenError: Error {}

@MainActor
struct SharedStoreMigrationTests {
    private func makeInMemoryContext() throws -> ModelContext {
        let container = try ModelContainer(
            for: SharedStore.schema,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return ModelContext(container)
    }

    private func makeInMemoryContainer() throws -> ModelContainer {
        try ModelContainer(
            for: SharedStore.schema,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    /// Isolated `UserDefaults` suite per test so migration-flag state never leaks between tests
    /// or the real `UserDefaults.standard`.
    private func makeIsolatedDefaults(named name: String) -> UserDefaults {
        let suiteName = "SharedStoreMigrationTests.\(name).\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test func appGroupIdMatchesExpectedIdentifier() {
        #expect(SharedStore.appGroupId == "group.eu.tamascom.concepts.BeerCoaster")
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

    @Test func copyAllPreservesSyncTimestampsAndDrinkTypeTombstone() throws {
        let legacy = try makeInMemoryContext()
        let shared = try makeInMemoryContext()
        let typeUpdatedAt = Date(timeIntervalSince1970: 1_000)
        let deletedAt = Date(timeIntervalSince1970: 1_100)
        let profileUpdatedAt = Date(timeIntervalSince1970: 1_200)
        let sessionUpdatedAt = Date(timeIntervalSince1970: 1_300)
        let logUpdatedAt = Date(timeIntervalSince1970: 1_400)
        let type = DrinkType(
            name: "Archived",
            abvPercent: 5,
            volumeMl: 500,
            isPreset: false,
            sortOrder: 4,
            updatedAt: typeUpdatedAt,
            deletedAt: deletedAt
        )
        let profile = UserProfile(bodyWeightKg: 80, sex: .male, updatedAt: profileUpdatedAt)
        let session = DrinkingSession(updatedAt: sessionUpdatedAt)
        let log = DrinkLog(
            alcoholGrams: 12.3,
            drinkTypeId: type.id,
            session: session,
            updatedAt: logUpdatedAt
        )
        legacy.insert(type)
        legacy.insert(profile)
        legacy.insert(session)
        legacy.insert(log)
        try legacy.save()

        try MigrationCopy.copyAll(from: legacy, to: shared)
        try shared.save()

        #expect(try shared.fetch(FetchDescriptor<DrinkType>()).first?.updatedAt == typeUpdatedAt)
        #expect(try shared.fetch(FetchDescriptor<DrinkType>()).first?.deletedAt == deletedAt)
        #expect(try shared.fetch(FetchDescriptor<UserProfile>()).first?.updatedAt == profileUpdatedAt)
        #expect(try shared.fetch(FetchDescriptor<DrinkingSession>()).first?.updatedAt == sessionUpdatedAt)
        #expect(try shared.fetch(FetchDescriptor<DrinkLog>()).first?.updatedAt == logUpdatedAt)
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

    // MARK: - migrateLegacyStoreIfNeeded decision branches

    @Test func migrateLegacyStoreIfNeededNoOpsWhenFlagAlreadySet() throws {
        let defaults = makeIsolatedDefaults(named: "flagAlreadySet")
        defaults.set(true, forKey: "BeerCoaster.didMigrateToAppGroup")
        let shared = try makeInMemoryContainer()

        var legacyFactoryCalled = false
        try SharedStore.migrateLegacyStoreIfNeeded(
            into: shared,
            defaults: defaults,
            legacyContainerFactory: {
                legacyFactoryCalled = true
                return try self.makeInMemoryContainer()
            }
        )

        #expect(!legacyFactoryCalled)
        #expect(defaults.bool(forKey: "BeerCoaster.didMigrateToAppGroup"))
        #expect(try ModelContext(shared).fetch(FetchDescriptor<DrinkType>()).isEmpty)
    }

    @Test func migrateLegacyStoreIfNeededSetsFlagWithoutCopyingWhenSharedAlreadyHasDrinkTypes() throws {
        let defaults = makeIsolatedDefaults(named: "sharedAlreadyPopulated")
        let shared = try makeInMemoryContainer()
        let sharedContext = ModelContext(shared)
        sharedContext.insert(DrinkType(name: "Lager", abvPercent: 5, volumeMl: 500, isPreset: true, sortOrder: 0))
        try sharedContext.save()

        var legacyFactoryCalled = false
        try SharedStore.migrateLegacyStoreIfNeeded(
            into: shared,
            defaults: defaults,
            legacyContainerFactory: {
                legacyFactoryCalled = true
                return try self.makeInMemoryContainer()
            }
        )

        #expect(!legacyFactoryCalled)
        #expect(defaults.bool(forKey: "BeerCoaster.didMigrateToAppGroup"))
        #expect(try sharedContext.fetch(FetchDescriptor<DrinkType>()).count == 1)
    }

    @Test func migrateLegacyStoreIfNeededLeavesFlagUnsetAndRethrowsWhenLegacyOpenFails() throws {
        let defaults = makeIsolatedDefaults(named: "legacyOpenFails")
        let shared = try makeInMemoryContainer()

        #expect(throws: StubLegacyOpenError.self) {
            try SharedStore.migrateLegacyStoreIfNeeded(
                into: shared,
                defaults: defaults,
                legacyContainerFactory: {
                    throw StubLegacyOpenError()
                }
            )
        }

        #expect(!defaults.bool(forKey: "BeerCoaster.didMigrateToAppGroup"))
    }

    @Test func migrateLegacyStoreIfNeededCopiesFromLegacyAndSetsFlagOnSuccess() throws {
        let defaults = makeIsolatedDefaults(named: "successfulCopy")
        let shared = try makeInMemoryContainer()
        let legacy = try makeInMemoryContainer()
        let legacyContext = ModelContext(legacy)
        legacyContext.insert(DrinkType(name: "Wine", abvPercent: 12, volumeMl: 150, isPreset: true, sortOrder: 0))
        try legacyContext.save()

        try SharedStore.migrateLegacyStoreIfNeeded(
            into: shared,
            defaults: defaults,
            legacyContainerFactory: { legacy }
        )

        #expect(defaults.bool(forKey: "BeerCoaster.didMigrateToAppGroup"))
        let sharedTypes = try ModelContext(shared).fetch(FetchDescriptor<DrinkType>())
        #expect(sharedTypes.count == 1)
        #expect(sharedTypes.first?.name == "Wine")
    }
}
