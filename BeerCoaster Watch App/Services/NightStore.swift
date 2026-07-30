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
        context.delete(last)
        session.updatedAt = .now
        try? context.save()
        onDeleteDrinkLog?(last.id)
        onChange?()
    }

    func endNight(at date: Date = .now) {
        guard let session = activeSession() else { return }
        session.endedAt = date
        session.updatedAt = .now
        try? context.save()
        onChange?()
    }

    /// Session-level Widmark estimate: sum `alcoholGrams`, eliminate once from earliest log time to `at`, clamp once.
    func currentEstimate(at date: Date = .now) -> Double {
        guard let profile = profile(), let session = activeSession(), !session.logs.isEmpty else { return 0 }
        let totalGrams = session.logs.reduce(0) { $0 + $1.alcoholGrams }
        let start = session.logs.map(\.loggedAt).min() ?? session.startedAt
        let hours = max(0, date.timeIntervalSince(start) / 3600.0)
        return AlcoholMath.estimatedBACgPerDl(
            alcoholGrams: totalGrams,
            bodyWeightKg: profile.bodyWeightKg,
            r: profile.sex.distributionRatio,
            hoursElapsed: hours
        )
    }
}
