import Foundation
import Testing
import BeerCoasterCore

struct SyncPayloadCodecTests {
    @Test func roundTripPreservesWatchSnapshot() throws {
        let id = UUID()
        let deleted = UUID()
        let snap = SyncSnapshot(
            schemaVersion: SyncSnapshot.currentSchemaVersion,
            sentAt: Date(timeIntervalSince1970: 1_800_000_000),
            source: .watch,
            drinkTypes: nil,
            userProfile: nil,
            sessions: [
                SessionDTO(
                    id: id,
                    startedAt: Date(timeIntervalSince1970: 1_800_000_000),
                    endedAt: nil,
                    updatedAt: Date(timeIntervalSince1970: 1_800_000_000)
                )
            ],
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: [deleted]
        )
        let data = try SyncPayloadCodec.encode(snap)
        let decoded = try SyncPayloadCodec.decode(data)
        #expect(decoded == snap)
    }
}
