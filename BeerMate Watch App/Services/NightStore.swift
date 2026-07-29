import Foundation
import SwiftData

@MainActor
final class NightStore {
    private let context: ModelContext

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
        let session: DrinkingSession
        if let active = activeSession() {
            session = active
        } else {
            session = DrinkingSession(startedAt: date)
            context.insert(session)
        }
        let grams = AlcoholMath.alcoholGrams(volumeMl: drink.volumeMl, abvPercent: drink.abvPercent)
        let entry = DrinkLog(loggedAt: date, alcoholGrams: grams, drinkTypeId: drink.id, session: session)
        context.insert(entry)
        try? context.save()
    }

    func undoLastLog() {
        guard let session = activeSession() else { return }
        guard let last = session.logs.max(by: { $0.loggedAt < $1.loggedAt }) else { return }
        context.delete(last)
        try? context.save()
    }

    func endNight(at date: Date = .now) {
        guard let session = activeSession() else { return }
        session.endedAt = date
        try? context.save()
    }

    /// Widmark-style session estimate: sum contribution of each drink as if consumed at loggedAt, eliminating until `at`.
    func currentEstimate(at date: Date = .now) -> Double {
        guard let profile = profile(), let session = activeSession() else { return 0 }
        let r = profile.sex.distributionRatio
        var total = 0.0
        for log in session.logs {
            let hours = max(0, date.timeIntervalSince(log.loggedAt) / 3600.0)
            total += AlcoholMath.estimatedBACgPerDl(
                alcoholGrams: log.alcoholGrams,
                bodyWeightKg: profile.bodyWeightKg,
                r: r,
                hoursElapsed: hours
            )
        }
        return total
    }
}
