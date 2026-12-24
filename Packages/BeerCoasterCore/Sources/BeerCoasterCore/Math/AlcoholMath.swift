import Foundation

public enum AlcoholMath {
    public static let ethanolDensityGramsPerMl = 0.789
    public static let eliminationRateBeta = 0.015


    public static func eliminationGramsPerHour(
        bodyWeightKg: Double,
        r: Double,
        beta: Double = eliminationRateBeta
    ) -> Double {
        let bodyWeightGrams = bodyWeightKg * 1000.0
        return beta * (bodyWeightGrams * r) / 100.0
    }

    /// Converts the internal percent-style value to per mille (‰) for display.
    public static func perMille(fromGramsPerDl value: Double) -> Double {
        value * 10
    }

    public static func alcoholGrams(volumeMl: Double, abvPercent: Double) -> Double {
        volumeMl * (abvPercent / 100.0) * ethanolDensityGramsPerMl
    }

    public static func estimatedBACgPerDl(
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
