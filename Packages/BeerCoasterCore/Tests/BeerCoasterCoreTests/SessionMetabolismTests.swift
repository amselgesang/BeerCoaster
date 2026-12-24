import Testing
import Foundation
import BeerCoasterCore

struct SessionMetabolismTests {
    let t0 = Date(timeIntervalSince1970: 1_000_000)

    @Test func oneDrinkAfterOneHour() {
        let id = UUID()
        let drinks = [DrinkAlcoholSnapshot(id: id, loggedAt: t0, alcoholGrams: 19.725, name: "Beer")]
        let at = t0.addingTimeInterval(3600)
        let result = SessionMetabolism.compute(drinks: drinks, bodyWeightKg: 70, r: 0.68, at: at)
        #expect(abs(result.gramsPerHour - 7.14) < 0.0001)
        #expect(abs(result.rowsOldestFirst[0].remainingGrams - (19.725 - 7.14)) < 0.01)
        #expect(abs(result.remainingMetabolismHours - result.totalRemainingGrams / 7.14) < 0.001)
    }

    @Test func fifoOldestClearsBeforeNewestShrinks() {
        let a = UUID(); let b = UUID()
        let drinks = [
            DrinkAlcoholSnapshot(id: a, loggedAt: t0, alcoholGrams: 10, name: "A"),
            DrinkAlcoholSnapshot(id: b, loggedAt: t0.addingTimeInterval(3600), alcoholGrams: 10, name: "B"),
        ]
        // At t0+2h: 2 hours of burn at 7.14 ≈ 14.28 g total burn.
        // From t0→t1 (1h): burn 7.14 from A → A left 2.86
        // From t1→t2 (1h): burn 7.14: finishes A (2.86) then 4.28 from B → B left 5.72
        let at = t0.addingTimeInterval(7200)
        let result = SessionMetabolism.compute(drinks: drinks, bodyWeightKg: 70, r: 0.68, at: at)
        let byId = Dictionary(uniqueKeysWithValues: result.rowsOldestFirst.map { ($0.id, $0) })
        #expect(abs(byId[a]!.remainingGrams - 0) < 0.05)
        #expect(abs(byId[b]!.remainingGrams - 5.72) < 0.05)
    }

    @Test func softDrinkStaysZeroAndDoesNotBlockBurn() {
        let soft = UUID(); let beer = UUID()
        let drinks = [
            DrinkAlcoholSnapshot(id: soft, loggedAt: t0, alcoholGrams: 0, name: "Soft drink"),
            DrinkAlcoholSnapshot(id: beer, loggedAt: t0, alcoholGrams: 19.725, name: "Beer"),
        ]
        let at = t0.addingTimeInterval(3600)
        let result = SessionMetabolism.compute(drinks: drinks, bodyWeightKg: 70, r: 0.68, at: at)
        let byId = Dictionary(uniqueKeysWithValues: result.rowsOldestFirst.map { ($0.id, $0) })
        #expect(byId[soft]!.remainingGrams == 0)
        #expect(abs(byId[beer]!.remainingGrams - (19.725 - 7.14)) < 0.01)
    }

    @Test func evaluationStopsAtQueryTimeBeforeLaterDrink() {
        let a = UUID(); let b = UUID()
        let drinks = [
            DrinkAlcoholSnapshot(id: a, loggedAt: t0, alcoholGrams: 19.725, name: "A"),
            DrinkAlcoholSnapshot(id: b, loggedAt: t0.addingTimeInterval(7200), alcoholGrams: 10, name: "B"),
        ]
        let at = t0.addingTimeInterval(3600) // 1h, before B
        let result = SessionMetabolism.compute(drinks: drinks, bodyWeightKg: 70, r: 0.68, at: at)
        let byId = Dictionary(uniqueKeysWithValues: result.rowsOldestFirst.map { ($0.id, $0) })
        #expect(abs(byId[a]!.remainingGrams - (19.725 - 7.14)) < 0.01)
        #expect(abs(byId[b]!.remainingGrams - 10) < 0.01)
    }

    @Test func burnDoesNotTouchFutureDrinks() {
        let a = UUID(); let b = UUID()
        let drinks = [
            DrinkAlcoholSnapshot(id: a, loggedAt: t0, alcoholGrams: 1, name: "A"),
            DrinkAlcoholSnapshot(id: b, loggedAt: t0.addingTimeInterval(3600), alcoholGrams: 10, name: "B"),
        ]
        let at = t0.addingTimeInterval(3600)
        let result = SessionMetabolism.compute(drinks: drinks, bodyWeightKg: 70, r: 0.68, at: at)
        let byId = Dictionary(uniqueKeysWithValues: result.rowsOldestFirst.map { ($0.id, $0) })
        #expect(byId[a]!.remainingGrams == 0) // 1g cleared in first hour (rate 7.14)
        #expect(abs(byId[b]!.remainingGrams - 10) < 0.01) // not yet burned at the instant B is logged
    }

    private func estimate(_ drinks: [(hours: Double, grams: Double)], atHours: Double) -> Double {
        SessionMetabolism.estimatedBACgPerDl(
            drinks: drinks.map {
                DrinkAlcoholSnapshot(id: UUID(), loggedAt: t0.addingTimeInterval($0.hours * 3600), alcoholGrams: $0.grams, name: "")
            },
            bodyWeightKg: 70,
            r: 0.68,
            at: t0.addingTimeInterval(atHours * 3600)
        )
    }

    private var freshBeer: Double {
        AlcoholMath.estimatedBACgPerDl(alcoholGrams: 19.725, bodyWeightKg: 70, r: 0.68, hoursElapsed: 0)
    }

    @Test func earlierSoftDrinkDoesNotLowerEstimate() {
        #expect(abs(estimate([(0, 0), (3, 19.725)], atHours: 3) - freshBeer) < 0.0001)
    }

    @Test func clearedGapDoesNotLowerEstimateOfLaterDrink() {
        #expect(abs(estimate([(0, 19.725), (6, 19.725)], atHours: 6) - freshBeer) < 0.0001)
        // Night never ended: next day's beer still counts in full.
        #expect(abs(estimate([(0, 19.725), (24, 19.725)], atHours: 24) - freshBeer) < 0.0001)
    }

    @Test func estimateMatchesSinglePassWidmarkWithoutGaps() {
        let expected = AlcoholMath.estimatedBACgPerDl(alcoholGrams: 3 * 19.725, bodyWeightKg: 70, r: 0.68, hoursElapsed: 3)
        #expect(abs(estimate([(0, 19.725), (1, 19.725), (2, 19.725)], atHours: 3) - expected) < 0.0001)
    }
}
