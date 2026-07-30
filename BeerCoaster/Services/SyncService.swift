import Foundation
import Combine
import SwiftData
import WatchConnectivity
import BeerCoasterCore

/// Bridges the iPhone's SwiftData store to the paired Watch app over WatchConnectivity.
///
/// Outbound snapshots are always sent as JSON files via `transferFile` (queued and
/// delivered by the system even across relaunches). Inbound files are decoded and merged
/// into the local store via `SyncMerge`/`SyncApplicator` from `BeerCoasterCore`.
@MainActor
final class SyncService: NSObject, ObservableObject, WCSessionDelegate {
    private var context: ModelContext?
    private let session: WCSession? = WCSession.isSupported() ? .default : nil

    func start(context: ModelContext) {
        self.context = context
        guard let session else { return }
        session.delegate = self
        session.activate()
    }

    /// Builds a fresh snapshot of iPhone-owned data (drink types, user profile) and
    /// queues it for delivery to the Watch.
    func enqueueOutbound() {
        guard let session, let context else { return }
        do {
            let snapshot = try SyncApplicator.buildIphoneSnapshot(from: context)
            let data = try SyncPayloadCodec.encode(snapshot)
            let url = try Self.writeTempFile(data: data)
            session.transferFile(url, metadata: nil)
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
            SyncMerge.apply(snapshot, to: &state, localRole: .iphone)
            try SyncApplicator.save(state, to: context)
            try context.save()
        } catch {
            print("SyncService: failed to apply incoming snapshot: \(error)")
        }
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

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func session(_ session: WCSession, didReceive file: WCSessionFile) {
        guard let data = try? Data(contentsOf: file.fileURL) else { return }
        Task { @MainActor [weak self] in
            self?.applyIncoming(data: data)
        }
    }
}
