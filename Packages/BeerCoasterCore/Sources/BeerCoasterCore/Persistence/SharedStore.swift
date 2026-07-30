import Foundation
import SwiftData

/// Owns the SwiftData `ModelContainer` shared between the Watch and iPhone apps
/// via an App Group, plus the one-time migration from the legacy per-app store.
public enum SharedStore {
    public static let appGroupId = "group.eu.tamascom.concepts.BeerCoaster"

    public static var schema: Schema {
        Schema([UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self])
    }

    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        if inMemory {
            return try ModelContainer(
                for: schema,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
        }
        let config = ModelConfiguration(
            "BeerCoaster",
            schema: schema,
            groupContainer: .identifier(appGroupId)
        )
        return try ModelContainer(for: schema, configurations: [config])
    }

    /// Copies from the default (pre-App-Group) on-disk store into `shared` the first time
    /// this runs after the app has moved to the shared store. Safe to call on every launch:
    /// it no-ops once the flag is set, and `MigrationCopy.copyAll` itself is idempotent.
    ///
    /// If opening or reading the legacy store throws, the flag is deliberately left **unset**
    /// and the error is rethrown, so the next launch retries the migration instead of silently
    /// losing the user's legacy data forever.
    ///
    /// - Parameter legacyContainerFactory: Injectable seam for tests to simulate a legacy-store
    ///   open failure without touching the file system. Defaults to opening the real on-disk
    ///   legacy `ModelContainer`.
    public static func migrateLegacyStoreIfNeeded(
        into shared: ModelContainer,
        defaults: UserDefaults = .standard,
        legacyContainerFactory: (() throws -> ModelContainer)? = nil
    ) throws {
        let flag = "BeerCoaster.didMigrateToAppGroup"
        if defaults.bool(forKey: flag) { return }

        let sharedContext = ModelContext(shared)
        let sharedTypes = try sharedContext.fetch(FetchDescriptor<DrinkType>())
        if !sharedTypes.isEmpty {
            defaults.set(true, forKey: flag)
            return
        }

        let makeLegacy = legacyContainerFactory ?? {
            try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema)])
        }
        let legacy = try makeLegacy()
        let legacyContext = ModelContext(legacy)
        let legacyTypes = try legacyContext.fetch(FetchDescriptor<DrinkType>())
        guard !legacyTypes.isEmpty else {
            defaults.set(true, forKey: flag)
            return
        }

        try MigrationCopy.copyAll(from: legacyContext, to: sharedContext)
        try sharedContext.save()
        defaults.set(true, forKey: flag)
    }
}

/// Pure copy logic between two `ModelContext`s, extracted for isolated in-memory testing.
/// Every entity copy is keyed by the model's stable `id`, so calling `copyAll` repeatedly
/// against the same destination is a no-op after the first successful run.
public enum MigrationCopy {
    public static func copyAll(from source: ModelContext, to destination: ModelContext) throws {
        try copyDrinkTypes(from: source, to: destination)
        try copyUserProfile(from: source, to: destination)
        let sessionsById = try copySessions(from: source, to: destination)
        try copyDrinkLogs(from: source, to: destination, sessionsById: sessionsById)
    }

    private static func copyDrinkTypes(from source: ModelContext, to destination: ModelContext) throws {
        let sourceTypes = try source.fetch(FetchDescriptor<DrinkType>())
        guard !sourceTypes.isEmpty else { return }
        let existingIds = Set(try destination.fetch(FetchDescriptor<DrinkType>()).map(\.id))
        for type in sourceTypes where !existingIds.contains(type.id) {
            destination.insert(
                DrinkType(
                    id: type.id,
                    name: type.name,
                    abvPercent: type.abvPercent,
                    volumeMl: type.volumeMl,
                    isPreset: type.isPreset,
                    sortOrder: type.sortOrder,
                    updatedAt: type.updatedAt,
                    deletedAt: type.deletedAt
                )
            )
        }
    }

    private static func copyUserProfile(from source: ModelContext, to destination: ModelContext) throws {
        guard try destination.fetch(FetchDescriptor<UserProfile>()).isEmpty else { return }
        guard let profile = try source.fetch(FetchDescriptor<UserProfile>()).first else { return }
        destination.insert(
            UserProfile(
                bodyWeightKg: profile.bodyWeightKg,
                sex: profile.sex,
                disclaimerAcceptedAt: profile.disclaimerAcceptedAt,
                updatedAt: profile.updatedAt
            )
        )
    }

    @discardableResult
    private static func copySessions(
        from source: ModelContext,
        to destination: ModelContext
    ) throws -> [UUID: DrinkingSession] {
        let sourceSessions = try source.fetch(FetchDescriptor<DrinkingSession>())
        var sessionsById = Dictionary(
            uniqueKeysWithValues: try destination.fetch(FetchDescriptor<DrinkingSession>()).map { ($0.id, $0) }
        )
        guard !sourceSessions.isEmpty else { return sessionsById }
        for session in sourceSessions where sessionsById[session.id] == nil {
            let copy = DrinkingSession(
                id: session.id,
                startedAt: session.startedAt,
                endedAt: session.endedAt,
                updatedAt: session.updatedAt
            )
            destination.insert(copy)
            sessionsById[session.id] = copy
        }
        return sessionsById
    }

    private static func copyDrinkLogs(
        from source: ModelContext,
        to destination: ModelContext,
        sessionsById: [UUID: DrinkingSession]
    ) throws {
        let sourceLogs = try source.fetch(FetchDescriptor<DrinkLog>())
        guard !sourceLogs.isEmpty else { return }
        let existingIds = Set(try destination.fetch(FetchDescriptor<DrinkLog>()).map(\.id))
        for log in sourceLogs where !existingIds.contains(log.id) {
            let relinkedSession = log.session.flatMap { sessionsById[$0.id] }
            destination.insert(
                DrinkLog(
                    id: log.id,
                    loggedAt: log.loggedAt,
                    alcoholGrams: log.alcoholGrams,
                    drinkTypeId: log.drinkTypeId,
                    session: relinkedSession,
                    updatedAt: log.updatedAt
                )
            )
        }
    }
}
