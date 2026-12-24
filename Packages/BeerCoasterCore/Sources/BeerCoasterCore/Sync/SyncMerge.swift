import Foundation

public enum SyncRole: String {
    case watch
    case iphone
}

public enum SyncMerge {
    public static func apply(_ snapshot: SyncSnapshot, to state: inout LocalSyncState, localRole: SyncRole) {
        guard snapshot.source.rawValue != localRole.rawValue else { return }

        switch localRole {
        case .watch:
            applyDrinkTypes(snapshot.drinkTypes, to: &state)
            applyUserProfile(snapshot.userProfile, to: &state)
        case .iphone:
            applySessions(snapshot.sessions, to: &state)
            applyDrinkLogs(snapshot.drinkLogs, to: &state)
            applyDeletedSessionIds(snapshot.deletedSessionIds, to: &state)
            applyDeletedDrinkLogIds(snapshot.deletedDrinkLogIds, to: &state)
        }
    }

    private static func applyDrinkTypes(_ incoming: [DrinkTypeDTO]?, to state: inout LocalSyncState) {
        // Deleted types travel as tombstones, so an empty catalog means the iPhone has not been
        // set up yet, not that the user removed everything. Keep the Watch's presets.
        guard let incoming, !incoming.isEmpty else { return }
        let incomingIds = Set(incoming.map(\.id))
        for dto in incoming {
            if let existing = state.drinkTypes[dto.id], dto.updatedAt < existing.updatedAt {
                continue
            }
            state.drinkTypes[dto.id] = dto
        }
        // iPhone catalog is authoritative: drop Watch-only rows not present in the snapshot.
        state.drinkTypes = state.drinkTypes.filter { incomingIds.contains($0.key) }
    }

    private static func applyUserProfile(_ incoming: UserProfileDTO?, to state: inout LocalSyncState) {
        guard let incoming else { return }
        if let existing = state.userProfile, incoming.updatedAt < existing.updatedAt {
            return
        }
        // Disclaimer acceptance is Watch onboarding state; never clear a local acceptance with nil.
        let disclaimer = incoming.disclaimerAcceptedAt ?? state.userProfile?.disclaimerAcceptedAt
        state.userProfile = UserProfileDTO(
            bodyWeightKg: incoming.bodyWeightKg,
            sexRaw: incoming.sexRaw,
            disclaimerAcceptedAt: disclaimer,
            updatedAt: incoming.updatedAt
        )
    }

    private static func applySessions(_ incoming: [SessionDTO]?, to state: inout LocalSyncState) {
        guard let incoming else { return }
        for dto in incoming {
            if let existing = state.sessions[dto.id], dto.updatedAt < existing.updatedAt {
                continue
            }
            state.sessions[dto.id] = dto
        }
    }

    private static func applyDrinkLogs(_ incoming: [DrinkLogDTO]?, to state: inout LocalSyncState) {
        guard let incoming else { return }
        for dto in incoming {
            if let existing = state.drinkLogs[dto.id], dto.updatedAt < existing.updatedAt {
                continue
            }
            state.drinkLogs[dto.id] = dto
        }
    }

    private static func applyDeletedSessionIds(_ ids: [UUID]?, to state: inout LocalSyncState) {
        guard let ids else { return }
        for id in ids {
            state.sessions.removeValue(forKey: id)
        }
    }

    private static func applyDeletedDrinkLogIds(_ ids: [UUID]?, to state: inout LocalSyncState) {
        guard let ids else { return }
        for id in ids {
            state.drinkLogs.removeValue(forKey: id)
        }
    }
}
