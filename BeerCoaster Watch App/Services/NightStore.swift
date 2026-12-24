import Foundation
import SwiftData
import BeerCoasterCore

@MainActor
final class NightStore {
    private let context: ModelContext
    var onChange: (() -> Void)?
    var onDeleteDrinkLog: ((UUID) -> Void)?

    init(context: ModelContext) {
        self.context = context
    }

    func activeSession() -> DrinkingSession? {
        let descriptor = FetchDescriptor<DrinkingSession>(
            predicate: #Predicate { $0.endedAt == nil },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        return try? context.fetch(descriptor).first
    }

    func profile() -> UserProfile? {
        (try? context.fetch(FetchDescriptor<UserProfile>()))?.first
    }

    var tonightDrinkCount: Int {
        activeSession()?.logs.count ?? 0
    }

    var tonightAlcoholGrams: Double {
        activeSession()?.logs.reduce(0) { $0 + $1.alcoholGrams } ?? 0
    }

    func log(drink: DrinkType, at date: Date = .now) {
        let updatedAt = Date.now
        let session: DrinkingSession
        if let active = activeSession() {
            session = active
        } else {
            session = DrinkingSession(startedAt: date, updatedAt: updatedAt)
            context.insert(session)
        }
        session.updatedAt = updatedAt
        let grams = AlcoholMath.alcoholGrams(volumeMl: drink.volumeMl, abvPercent: drink.abvPercent)
        let entry = DrinkLog(
            loggedAt: date,
            alcoholGrams: grams,
            drinkTypeId: drink.id,
            session: session,
            updatedAt: updatedAt
        )
        context.insert(entry)
        try? context.save()
        onChange?()
    }

    func undoLastLog() {
        guard let session = activeSession() else { return }
        guard let last = session.logs.max(by: { $0.loggedAt < $1.loggedAt }) else { return }
        // Read before deleting: a deleted model must not be accessed after the save.
        let deletedId = last.id
        context.delete(last)
        session.updatedAt = .now
        try? context.save()
        onDeleteDrinkLog?(deletedId)
        onChange?()
    }

    func endNight(at date: Date = .now) {
        guard let session = activeSession() else { return }
        session.endedAt = date
        session.updatedAt = .now
        try? context.save()
        onChange?()
    }

    /// Session-level Widmark estimate, based on the grams still remaining at `date`.
    func currentEstimate(at date: Date = .now) -> Double {
        guard let profile = profile(), let session = activeSession(), !session.logs.isEmpty else { return 0 }
        let drinks = session.logs.map { log in
            DrinkAlcoholSnapshot(id: log.id, loggedAt: log.loggedAt, alcoholGrams: log.alcoholGrams, name: "")
        }
        return SessionMetabolism.estimatedBACgPerDl(
            drinks: drinks,
            bodyWeightKg: profile.bodyWeightKg,
            r: profile.sex.distributionRatio,
            at: date
        )
    }
}
