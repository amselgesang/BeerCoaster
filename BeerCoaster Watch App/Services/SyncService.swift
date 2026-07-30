import Foundation
import SwiftData
import WatchConnectivity
import BeerCoasterCore

/// Bridges the Watch's SwiftData store to the paired iPhone app over WatchConnectivity.
///
/// Outbound snapshots are always sent as JSON files via `transferFile`. Inbound files are
/// decoded and merged into the local store via `SyncMerge`/`SyncApplicator` from
/// `BeerCoasterCore`. Sessions/logs deleted on the Watch are tracked in `UserDefaults` until
/// a transfer that included them finishes successfully, so a failed or dropped transfer
/// does not lose delete tombstones.
@MainActor
final class SyncService: NSObject, WCSessionDelegate {
    private enum DefaultsKey {
        static let deletedSessionIds = "SyncService.pendingDeletedSessionIds"
        static let deletedDrinkLogIds = "SyncService.pendingDeletedDrinkLogIds"
    }

    private struct PendingDeletePayload {
        let sessionIds: [UUID]
        let drinkLogIds: [UUID]
    }

    private var context: ModelContext?
    private let session: WCSession? = WCSession.isSupported() ? .default : nil
    private let defaults: UserDefaults
    /// Maps outbound file URLs to the delete IDs included in that snapshot.
    private var inFlightDeletes: [URL: PendingDeletePayload] = [:]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        super.init()
    }

    func start(context: ModelContext) {
        self.context = context
        guard let session else { return }
        session.delegate = self
        session.activate()
    }

    /// Marks a session as deleted so its id is included as a tombstone in the next
    /// outbound snapshot, even if the Watch is currently unreachable.
    func recordDeletedSession(_ id: UUID) {
        guard !pendingDeletedSessionIds.contains(id) else { return }
        pendingDeletedSessionIds.append(id)
    }

    /// Marks a drink log as deleted so its id is included as a tombstone in the next
    /// outbound snapshot, even if the Watch is currently unreachable.
    func recordDeletedDrinkLog(_ id: UUID) {
        guard !pendingDeletedDrinkLogIds.contains(id) else { return }
        pendingDeletedDrinkLogIds.append(id)
    }

    private(set) var pendingDeletedSessionIds: [UUID] {
        get { Self.uuids(defaults.stringArray(forKey: DefaultsKey.deletedSessionIds)) }
        set { defaults.set(newValue.map(\.uuidString), forKey: DefaultsKey.deletedSessionIds) }
    }

    private(set) var pendingDeletedDrinkLogIds: [UUID] {
        get { Self.uuids(defaults.stringArray(forKey: DefaultsKey.deletedDrinkLogIds)) }
        set { defaults.set(newValue.map(\.uuidString), forKey: DefaultsKey.deletedDrinkLogIds) }
    }

    private static func uuids(_ raw: [String]?) -> [UUID] {
        (raw ?? []).compactMap(UUID.init(uuidString:))
    }

    /// Builds a fresh snapshot of Watch-owned data (sessions, drink logs, and any pending
    /// deletions) and queues it for delivery to the iPhone. Pending deletions stay until
    /// `didFinish` reports success for that transfer.
    func enqueueOutbound() {
        guard let session, let context else { return }
        let deletedSessionIds = pendingDeletedSessionIds
        let deletedDrinkLogIds = pendingDeletedDrinkLogIds
        do {
            let snapshot = try SyncApplicator.buildWatchSnapshot(
                from: context,
                deletedSessionIds: deletedSessionIds,
                deletedDrinkLogIds: deletedDrinkLogIds
            )
            let data = try SyncPayloadCodec.encode(snapshot)
            let url = try Self.writeTempFile(data: data)
            session.transferFile(url, metadata: nil)
            inFlightDeletes[url] = PendingDeletePayload(
                sessionIds: deletedSessionIds,
                drinkLogIds: deletedDrinkLogIds
            )
        } catch {
            print("SyncService: failed to enqueue outbound snapshot: \(error)")
        }
    }

    private static func writeTempFile(data: Data) throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("sync-\(UUID().uuidString)")
            .appendingPathExtension("json")
        try data.write(to: url, options: .atomic)
        return url
    }

    private func applyIncoming(data: Data) {
        guard let context else { return }
        do {
            let snapshot = try SyncPayloadCodec.decode(data)
            var state = try SyncApplicator.loadState(from: context)
            SyncMerge.apply(snapshot, to: &state, localRole: .watch)
            try SyncApplicator.save(state, to: context)
            try context.save()
        } catch {
            print("SyncService: failed to apply incoming snapshot: \(error)")
        }
    }

    private func acknowledgeDeleteTransfer(fileURL: URL, error: (any Error)?) {
        guard let payload = inFlightDeletes.removeValue(forKey: fileURL) else { return }
        guard error == nil else { return }
        let doneSessions = Set(payload.sessionIds)
        let doneLogs = Set(payload.drinkLogIds)
        pendingDeletedSessionIds = pendingDeletedSessionIds.filter { !doneSessions.contains($0) }
        pendingDeletedDrinkLogIds = pendingDeletedDrinkLogIds.filter { !doneLogs.contains($0) }
    }

    // MARK: - WCSessionDelegate

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: (any Error)?
    ) {
        guard activationState == .activated, error == nil else { return }
        Task { @MainActor [weak self] in
            self?.enqueueOutbound()
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        guard session.isReachable else { return }
        Task { @MainActor [weak self] in
            self?.enqueueOutbound()
        }
    }

    nonisolated func session(
        _ session: WCSession,
        didFinish fileTransfer: WCSessionFileTransfer,
        error: (any Error)?
    ) {
        let url = fileTransfer.file.fileURL
        Task { @MainActor [weak self] in
            self?.acknowledgeDeleteTransfer(fileURL: url, error: error)
        }
    }

    nonisolated func session(_ session: WCSession, didReceive file: WCSessionFile) {
        guard let data = try? Data(contentsOf: file.fileURL) else { return }
        Task { @MainActor [weak self] in
            self?.applyIncoming(data: data)
        }
    }
}
