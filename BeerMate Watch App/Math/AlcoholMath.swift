import Foundation

enum AlcoholMath {
    static let ethanolDensityGramsPerMl = 0.789
    static let eliminationRateBeta = 0.015


    static func eliminationGramsPerHour(
        bodyWeightKg: Double,
        r: Double,
        beta: Double = eliminationRateBeta
    ) -> Double {
        let bodyWeightGrams = bodyWeightKg * 1000.0
        return beta * (bodyWeightGrams * r) / 100.0
    }

    static func alcoholGrams(volumeMl: Double, abvPercent: Double) -> Double {
        volumeMl * (abvPercent / 100.0) * ethanolDensityGramsPerMl
    }

    static func estimatedBACgPerDl(
        alcoholGrams: Double,
        bodyWeightKg: Double,
        r: Double,
        hoursElapsed: Double,
        beta: Double = eliminationRateBeta
    ) -> Double {
        let bodyWeightGrams = bodyWeightKg * 1000.0
        let raw = (alcoholGrams / (bodyWeightGrams * r)) * 100.0 - (beta * hoursElapsed)
        return max(0, raw)
    }
}
