import Foundation
import BeerCoasterCore

/// Everything the Watch shows about the running night at one moment.
struct NightStatus {
    let perMille: Double
    let metabolism: SessionMetabolismResult
    /// The most recently logged drink, or `nil` if it is no longer in the catalog.
    let lastDrink: DrinkType?
}

extension NightStore {
    /// `nil` when there is no profile yet or nothing has been logged tonight.
    func status(at date: Date, drinkTypes: [DrinkType]) -> NightStatus? {
        guard let profile = profile(), let session = activeSession(), !session.logs.isEmpty else { return nil }
        let typesById = Dictionary(drinkTypes.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let snapshots = session.logs.map { log in
            DrinkAlcoholSnapshot(
                id: log.id,
                loggedAt: log.loggedAt,
                alcoholGrams: log.alcoholGrams,
                name: typesById[log.drinkTypeId]?.displayName ?? String(localized: "Drink")
            )
        }
        let metabolism = SessionMetabolism.compute(
            drinks: snapshots,
            bodyWeightKg: profile.bodyWeightKg,
            r: profile.sex.distributionRatio,
            at: date
        )
        let lastLog = session.logs.max { $0.loggedAt < $1.loggedAt }
        let lastDrink = lastLog.flatMap { typesById[$0.drinkTypeId] }
        return NightStatus(
            perMille: AlcoholMath.perMille(fromGramsPerDl: currentEstimate(at: date)),
            metabolism: metabolism,
            lastDrink: lastDrink?.deletedAt == nil ? lastDrink : nil
        )
    }
}
