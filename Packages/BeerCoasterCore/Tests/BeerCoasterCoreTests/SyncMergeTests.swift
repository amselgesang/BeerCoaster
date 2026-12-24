import Foundation
import Testing
import BeerCoasterCore

struct SyncMergeTests {
    let t0 = Date(timeIntervalSince1970: 1_800_000_000)
    let t1 = Date(timeIntervalSince1970: 1_800_000_100)

    @Test func iphoneAppliesWatchLog() {
        var state = LocalSyncState()
        let logId = UUID()
        let sessionId = UUID()
        let typeId = UUID()
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .watch,
            drinkTypes: nil,
            userProfile: nil,
            sessions: [SessionDTO(id: sessionId, startedAt: t0, endedAt: nil, updatedAt: t0)],
            drinkLogs: [
                DrinkLogDTO(
                    id: logId,
                    loggedAt: t0,
                    alcoholGrams: 19.725,
                    drinkTypeId: typeId,
                    sessionId: sessionId,
                    updatedAt: t0
                )
            ],
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .iphone)
        #expect(state.drinkLogs[logId]?.alcoholGrams == 19.725)
        #expect(state.sessions[sessionId] != nil)
    }

    @Test func watchIgnoresPeerSessionOverwrite() {
        var state = LocalSyncState()
        let sessionId = UUID()
        state.sessions[sessionId] = SessionDTO(id: sessionId, startedAt: t0, endedAt: nil, updatedAt: t1)
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .iphone,
            drinkTypes: nil,
            userProfile: nil,
            sessions: [SessionDTO(id: sessionId, startedAt: t0, endedAt: t0, updatedAt: t0)],
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .watch)
        #expect(state.sessions[sessionId]?.endedAt == nil)
    }

    @Test func watchAppliesIphoneDrinkTypeTombstone() {
        var state = LocalSyncState()
        let id = UUID()
        state.drinkTypes[id] = DrinkTypeDTO(
            id: id, name: "Beer", abvPercent: 5, volumeMl: 500,
            isPreset: true, sortOrder: 0, updatedAt: t0, deletedAt: nil
        )
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .iphone,
            drinkTypes: [
                DrinkTypeDTO(
                    id: id, name: "Beer", abvPercent: 5, volumeMl: 500,
                    isPreset: true, sortOrder: 0, updatedAt: t1, deletedAt: t1
                )
            ],
            userProfile: nil,
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .watch)
        #expect(state.drinkTypes[id]?.deletedAt == t1)
    }

    @Test func iphoneAppliesDeletedDrinkLogIds() {
        var state = LocalSyncState()
        let logId = UUID()
        state.drinkLogs[logId] = DrinkLogDTO(
            id: logId, loggedAt: t0, alcoholGrams: 1,
            drinkTypeId: UUID(), sessionId: UUID(), updatedAt: t0
        )
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .watch,
            drinkTypes: nil,
            userProfile: nil,
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: [logId]
        )
        SyncMerge.apply(snap, to: &state, localRole: .iphone)
        #expect(state.drinkLogs[logId] == nil)
    }

    @Test func skipOlderUpdatedAtOnPeerOwnedRow() {
        var state = LocalSyncState()
        let id = UUID()
        state.drinkTypes[id] = DrinkTypeDTO(
            id: id, name: "Wine", abvPercent: 12, volumeMl: 150,
            isPreset: true, sortOrder: 1, updatedAt: t1, deletedAt: nil
        )
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .iphone,
            drinkTypes: [
                DrinkTypeDTO(
                    id: id, name: "Old", abvPercent: 12, volumeMl: 150,
                    isPreset: true, sortOrder: 1, updatedAt: t0, deletedAt: nil
                )
            ],
            userProfile: nil,
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .watch)
        #expect(state.drinkTypes[id]?.name == "Wine")
    }

    @Test func watchPreservesDisclaimerWhenIphoneSendsNil() {
        var state = LocalSyncState()
        let accepted = Date(timeIntervalSince1970: 1_700_000_000)
        state.userProfile = UserProfileDTO(
            bodyWeightKg: 80,
            sexRaw: Sex.male.rawValue,
            disclaimerAcceptedAt: accepted,
            updatedAt: t0
        )
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .iphone,
            drinkTypes: nil,
            userProfile: UserProfileDTO(
                bodyWeightKg: 75,
                sexRaw: Sex.female.rawValue,
                disclaimerAcceptedAt: nil,
                updatedAt: t1
            ),
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .watch)
        #expect(state.userProfile?.bodyWeightKg == 75)
        #expect(state.userProfile?.sexRaw == Sex.female.rawValue)
        #expect(state.userProfile?.disclaimerAcceptedAt == accepted)
    }

    @Test func watchDropsCatalogRowsMissingFromIphoneSnapshot() {
        var state = LocalSyncState()
        let keepId = UUID()
        let orphanId = UUID()
        state.drinkTypes[keepId] = DrinkTypeDTO(
            id: keepId, name: "Beer", abvPercent: 5, volumeMl: 500,
            isPreset: true, sortOrder: 0, updatedAt: t0, deletedAt: nil
        )
        state.drinkTypes[orphanId] = DrinkTypeDTO(
            id: orphanId, name: "Orphan", abvPercent: 5, volumeMl: 500,
            isPreset: true, sortOrder: 1, updatedAt: t0, deletedAt: nil
        )
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .iphone,
            drinkTypes: [
                DrinkTypeDTO(
                    id: keepId, name: "Beer", abvPercent: 5, volumeMl: 500,
                    isPreset: true, sortOrder: 0, updatedAt: t1, deletedAt: nil
                )
            ],
            userProfile: nil,
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .watch)
        #expect(state.drinkTypes[keepId] != nil)
        #expect(state.drinkTypes[orphanId] == nil)
    }

    @Test func watchKeepsCatalogWhenIphoneSendsEmptyCatalog() {
        var state = LocalSyncState()
        let beerId = UUID()
        state.drinkTypes[beerId] = DrinkTypeDTO(
            id: beerId, name: "Beer", abvPercent: 5, volumeMl: 500,
            isPreset: true, sortOrder: 0, updatedAt: t0, deletedAt: nil
        )
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .iphone,
            drinkTypes: [],
            userProfile: nil,
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .watch)
        #expect(state.drinkTypes[beerId] != nil)
    }
}
