import Foundation
import SwiftData
import Testing
@testable import BeerCoasterCore

struct SyncApplicatorTests {
    @Test func loadStateMapsSessionAndLogFromSwiftData() throws {
        let container = try SharedStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let session = DrinkingSession(startedAt: .now, updatedAt: .now)
        let typeId = UUID()
        let log = DrinkLog(alcoholGrams: 12.5, drinkTypeId: typeId, session: session, updatedAt: .now)
        context.insert(session)
        context.insert(log)
        try context.save()

        let state = try SyncApplicator.loadState(from: context)

        #expect(state.sessions[session.id]?.startedAt == session.startedAt)
        #expect(state.drinkLogs[log.id]?.sessionId == session.id)
        #expect(state.drinkLogs[log.id]?.drinkTypeId == typeId)
    }

    @Test func loadMergeSaveRoundTripsWatchSnapshotIntoStore() throws {
        let container = try SharedStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let session = DrinkingSession(startedAt: .now, updatedAt: .now)
        context.insert(session)
        try context.save()

        var state = try SyncApplicator.loadState(from: context)
        let logId = UUID()
        let typeId = UUID()
        let snapshot = SyncSnapshot(
            schemaVersion: SyncSnapshot.currentSchemaVersion,
            sentAt: .now,
            source: .watch,
            drinkTypes: nil,
            userProfile: nil,
            sessions: [SessionDTO(id: session.id, startedAt: session.startedAt, endedAt: nil, updatedAt: session.updatedAt)],
            drinkLogs: [
                DrinkLogDTO(
                    id: logId,
                    loggedAt: .now,
                    alcoholGrams: 19.7,
                    drinkTypeId: typeId,
                    sessionId: session.id,
                    updatedAt: .now
                )
            ],
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )

        SyncMerge.apply(snapshot, to: &state, localRole: .iphone)
        try SyncApplicator.save(state, to: context)
        try context.save()

        let logs = try context.fetch(FetchDescriptor<DrinkLog>())
        #expect(logs.count == 1)
        #expect(logs.first?.session?.id == session.id)
        #expect(logs.first?.alcoholGrams == 19.7)
    }

    @Test func saveRemovesSessionsAndLogsDroppedFromState() throws {
        let container = try SharedStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let session = DrinkingSession(startedAt: .now, updatedAt: .now)
        let log = DrinkLog(alcoholGrams: 5, drinkTypeId: UUID(), session: session, updatedAt: .now)
        context.insert(session)
        context.insert(log)
        try context.save()

        var state = try SyncApplicator.loadState(from: context)
        let deleteSnapshot = SyncSnapshot(
            schemaVersion: SyncSnapshot.currentSchemaVersion,
            sentAt: .now,
            source: .watch,
            drinkTypes: nil,
            userProfile: nil,
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: [session.id],
            deletedDrinkLogIds: [log.id]
        )
        SyncMerge.apply(deleteSnapshot, to: &state, localRole: .iphone)
        try SyncApplicator.save(state, to: context)
        try context.save()

        #expect(try context.fetch(FetchDescriptor<DrinkingSession>()).isEmpty)
        #expect(try context.fetch(FetchDescriptor<DrinkLog>()).isEmpty)
    }

    @Test func buildWatchSnapshotIncludesSessionsLogsAndDeletedIds() throws {
        let container = try SharedStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let session = DrinkingSession(startedAt: .now, updatedAt: .now)
        let log = DrinkLog(alcoholGrams: 8, drinkTypeId: UUID(), session: session, updatedAt: .now)
        context.insert(session)
        context.insert(log)
        try context.save()

        let deletedId = UUID()
        let snapshot = try SyncApplicator.buildWatchSnapshot(
            from: context,
            deletedSessionIds: [deletedId],
            deletedDrinkLogIds: []
        )

        #expect(snapshot.source == .watch)
        #expect(snapshot.sessions?.map(\.id) == [session.id])
        #expect(snapshot.drinkLogs?.map(\.id) == [log.id])
        #expect(snapshot.deletedSessionIds == [deletedId])
        #expect(snapshot.drinkTypes == nil)
    }

    @Test func buildIphoneSnapshotIncludesTombstonedDrinkTypes() throws {
        let container = try SharedStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let deletedType = DrinkType(
            name: "Old", abvPercent: 5, volumeMl: 330,
            isPreset: false, sortOrder: 0, updatedAt: .now, deletedAt: .now
        )
        context.insert(deletedType)
        try context.save()

        let snapshot = try SyncApplicator.buildIphoneSnapshot(from: context)

        #expect(snapshot.source == .iphone)
        #expect(snapshot.drinkTypes?.first(where: { $0.id == deletedType.id })?.deletedAt != nil)
        #expect(snapshot.sessions == nil)
    }
}
