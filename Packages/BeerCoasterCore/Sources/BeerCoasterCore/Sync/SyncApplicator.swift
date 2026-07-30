import Foundation
import SwiftData

/// Bridges the pure `LocalSyncState`/`SyncMerge` model to the SwiftData store.
public enum SyncApplicator {
    public static func loadState(from context: ModelContext) throws -> LocalSyncState {
        var state = LocalSyncState()

        for type in try context.fetch(FetchDescriptor<DrinkType>()) {
            state.drinkTypes[type.id] = DrinkTypeDTO(
                id: type.id,
                name: type.name,
                abvPercent: type.abvPercent,
                volumeMl: type.volumeMl,
                isPreset: type.isPreset,
                sortOrder: type.sortOrder,
                updatedAt: type.updatedAt,
                deletedAt: type.deletedAt
            )
        }

        if let profile = try context.fetch(FetchDescriptor<UserProfile>()).first {
            state.userProfile = UserProfileDTO(
                bodyWeightKg: profile.bodyWeightKg,
                sexRaw: profile.sexRaw,
                disclaimerAcceptedAt: profile.disclaimerAcceptedAt,
                updatedAt: profile.updatedAt
            )
        }

        for session in try context.fetch(FetchDescriptor<DrinkingSession>()) {
            state.sessions[session.id] = SessionDTO(
                id: session.id,
                startedAt: session.startedAt,
                endedAt: session.endedAt,
                updatedAt: session.updatedAt
            )
        }

        for log in try context.fetch(FetchDescriptor<DrinkLog>()) {
            guard let sessionId = log.session?.id else { continue }
            state.drinkLogs[log.id] = DrinkLogDTO(
                id: log.id,
                loggedAt: log.loggedAt,
                alcoholGrams: log.alcoholGrams,
                drinkTypeId: log.drinkTypeId,
                sessionId: sessionId,
                updatedAt: log.updatedAt
            )
        }

        return state
    }

    public static func save(_ state: LocalSyncState, to context: ModelContext) throws {
        try saveDrinkTypes(state.drinkTypes, to: context)
        try saveUserProfile(state.userProfile, to: context)
        let sessionsById = try saveSessions(state.sessions, to: context)
        try saveDrinkLogs(state.drinkLogs, to: context, sessionsById: sessionsById)
    }

    public static func buildWatchSnapshot(
        from context: ModelContext,
        deletedSessionIds: [UUID],
        deletedDrinkLogIds: [UUID],
        now: Date = .now
    ) throws -> SyncSnapshot {
        let sessions = try context.fetch(FetchDescriptor<DrinkingSession>()).map { session in
            SessionDTO(id: session.id, startedAt: session.startedAt, endedAt: session.endedAt, updatedAt: session.updatedAt)
        }
        let drinkLogs = try context.fetch(FetchDescriptor<DrinkLog>()).compactMap { log -> DrinkLogDTO? in
            guard let sessionId = log.session?.id else { return nil }
            return DrinkLogDTO(
                id: log.id,
                loggedAt: log.loggedAt,
                alcoholGrams: log.alcoholGrams,
                drinkTypeId: log.drinkTypeId,
                sessionId: sessionId,
                updatedAt: log.updatedAt
            )
        }

        return SyncSnapshot(
            schemaVersion: SyncSnapshot.currentSchemaVersion,
            sentAt: now,
            source: .watch,
            drinkTypes: nil,
            userProfile: nil,
            sessions: sessions,
            drinkLogs: drinkLogs,
            deletedSessionIds: deletedSessionIds,
            deletedDrinkLogIds: deletedDrinkLogIds
        )
    }

    public static func buildIphoneSnapshot(from context: ModelContext, now: Date = .now) throws -> SyncSnapshot {
        let drinkTypes = try context.fetch(FetchDescriptor<DrinkType>()).map { type in
            DrinkTypeDTO(
                id: type.id,
                name: type.name,
                abvPercent: type.abvPercent,
                volumeMl: type.volumeMl,
                isPreset: type.isPreset,
                sortOrder: type.sortOrder,
                updatedAt: type.updatedAt,
                deletedAt: type.deletedAt
            )
        }
        let userProfile = try context.fetch(FetchDescriptor<UserProfile>()).first.map { profile in
            UserProfileDTO(
                bodyWeightKg: profile.bodyWeightKg,
                sexRaw: profile.sexRaw,
                disclaimerAcceptedAt: profile.disclaimerAcceptedAt,
                updatedAt: profile.updatedAt
            )
        }

        return SyncSnapshot(
            schemaVersion: SyncSnapshot.currentSchemaVersion,
            sentAt: now,
            source: .iphone,
            drinkTypes: drinkTypes,
            userProfile: userProfile,
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
    }

    private static func saveDrinkTypes(_ incoming: [UUID: DrinkTypeDTO], to context: ModelContext) throws {
        let existingTypes = try context.fetch(FetchDescriptor<DrinkType>())
        var existingById = Dictionary(uniqueKeysWithValues: existingTypes.map { ($0.id, $0) })

        for type in existingTypes where incoming[type.id] == nil {
            context.delete(type)
            existingById.removeValue(forKey: type.id)
        }

        for (id, dto) in incoming {
            if let existing = existingById[id] {
                existing.name = dto.name
                existing.abvPercent = dto.abvPercent
                existing.volumeMl = dto.volumeMl
                existing.isPreset = dto.isPreset
                existing.sortOrder = dto.sortOrder
                existing.updatedAt = dto.updatedAt
                existing.deletedAt = dto.deletedAt
            } else {
                let type = DrinkType(
                    id: dto.id,
                    name: dto.name,
                    abvPercent: dto.abvPercent,
                    volumeMl: dto.volumeMl,
                    isPreset: dto.isPreset,
                    sortOrder: dto.sortOrder,
                    updatedAt: dto.updatedAt,
                    deletedAt: dto.deletedAt
                )
                context.insert(type)
                existingById[id] = type
            }
        }
    }

    private static func saveUserProfile(_ incoming: UserProfileDTO?, to context: ModelContext) throws {
        guard let incoming else { return }
        if let existing = try context.fetch(FetchDescriptor<UserProfile>()).first {
            existing.bodyWeightKg = incoming.bodyWeightKg
            existing.sexRaw = incoming.sexRaw
            existing.disclaimerAcceptedAt = incoming.disclaimerAcceptedAt
            existing.updatedAt = incoming.updatedAt
        } else {
            context.insert(
                UserProfile(
                    bodyWeightKg: incoming.bodyWeightKg,
                    sex: Sex(rawValue: incoming.sexRaw) ?? .male,
                    disclaimerAcceptedAt: incoming.disclaimerAcceptedAt,
                    updatedAt: incoming.updatedAt
                )
            )
        }
    }

    @discardableResult
    private static func saveSessions(
        _ incoming: [UUID: SessionDTO],
        to context: ModelContext
    ) throws -> [UUID: DrinkingSession] {
        let existingSessions = try context.fetch(FetchDescriptor<DrinkingSession>())
        var sessionsById = Dictionary(uniqueKeysWithValues: existingSessions.map { ($0.id, $0) })

        for session in existingSessions where incoming[session.id] == nil {
            context.delete(session)
            sessionsById.removeValue(forKey: session.id)
        }

        for (id, dto) in incoming {
            if let existing = sessionsById[id] {
                existing.startedAt = dto.startedAt
                existing.endedAt = dto.endedAt
                existing.updatedAt = dto.updatedAt
            } else {
                let session = DrinkingSession(
                    id: dto.id,
                    startedAt: dto.startedAt,
                    endedAt: dto.endedAt,
                    updatedAt: dto.updatedAt
                )
                context.insert(session)
                sessionsById[id] = session
            }
        }
        return sessionsById
    }

    private static func saveDrinkLogs(
        _ incoming: [UUID: DrinkLogDTO],
        to context: ModelContext,
        sessionsById: [UUID: DrinkingSession]
    ) throws {
        let existingLogs = try context.fetch(FetchDescriptor<DrinkLog>())
        var logsById = Dictionary(uniqueKeysWithValues: existingLogs.map { ($0.id, $0) })

        for log in existingLogs where incoming[log.id] == nil {
            context.delete(log)
            logsById.removeValue(forKey: log.id)
        }

        for (id, dto) in incoming {
            let session = sessionsById[dto.sessionId]
            if let existing = logsById[id] {
                existing.loggedAt = dto.loggedAt
                existing.alcoholGrams = dto.alcoholGrams
                existing.drinkTypeId = dto.drinkTypeId
                existing.session = session
                existing.updatedAt = dto.updatedAt
            } else {
                context.insert(
                    DrinkLog(
                        id: dto.id,
                        loggedAt: dto.loggedAt,
                        alcoholGrams: dto.alcoholGrams,
                        drinkTypeId: dto.drinkTypeId,
                        session: session,
                        updatedAt: dto.updatedAt
                    )
                )
            }
        }
    }
}
