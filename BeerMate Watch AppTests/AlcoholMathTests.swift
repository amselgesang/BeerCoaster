import Testing
@testable import BeerMate_Watch_App

struct AlcoholMathTests {
    @Test func beer500ml5percentGrams() {
        let grams = AlcoholMath.alcoholGrams(volumeMl: 500, abvPercent: 5)
        #expect(abs(grams - 19.725) < 0.0001)
    }

    @Test func softDrinkZeroGrams() {
        #expect(AlcoholMath.alcoholGrams(volumeMl: 330, abvPercent: 0) == 0)
    }

    @Test func bacAtDrinkTimeMale70kgOneBeer() {
        // 19.725 / (70000 * 0.68) * 100 ≈ 0.041445
        let bac = AlcoholMath.estimatedBACgPerDl(
            alcoholGrams: 19.725,
            bodyWeightKg: 70,
            r: 0.68,
            hoursElapsed: 0
        )
        #expect(abs(bac - 0.041445378) < 0.00001)
    }

    @Test func bacClampedNonNegativeAfterLongTime() {
        let bac = AlcoholMath.estimatedBACgPerDl(
            alcoholGrams: 19.725,
            bodyWeightKg: 70,
            r: 0.68,
            hoursElapsed: 10
        )
        #expect(bac == 0)
    }

    @Test func eliminationGramsPerHourMale70kg() {
        // 0.015 * (70000 * 0.68) / 100 = 7.14
        let rate = AlcoholMath.eliminationGramsPerHour(bodyWeightKg: 70, r: 0.68)
        #expect(abs(rate - 7.14) < 0.0001)
    }
}
