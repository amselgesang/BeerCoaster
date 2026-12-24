import Foundation

public struct DrinkAlcoholSnapshot: Equatable {
    public let id: UUID
    public let loggedAt: Date
    public let alcoholGrams: Double
    public let name: String

    public init(id: UUID, loggedAt: Date, alcoholGrams: Double, name: String) {
        self.id = id
        self.loggedAt = loggedAt
        self.alcoholGrams = alcoholGrams
        self.name = name
    }
}

public struct SessionDrinkRemaining: Equatable {
    public let id: UUID
    public let loggedAt: Date
    public let name: String
    public let originalGrams: Double
    public let remainingGrams: Double
    public var fractionRemaining: Double { originalGrams > 0 ? remainingGrams / originalGrams : 0 }

    public init(
        id: UUID,
        loggedAt: Date,
        name: String,
        originalGrams: Double,
        remainingGrams: Double
    ) {
        self.id = id
        self.loggedAt = loggedAt
        self.name = name
        self.originalGrams = originalGrams
        self.remainingGrams = remainingGrams
    }
}

public struct SessionMetabolismResult: Equatable {
    public let rowsOldestFirst: [SessionDrinkRemaining]
    public var totalRemainingGrams: Double { rowsOldestFirst.reduce(0) { $0 + $1.remainingGrams } }
    public let gramsPerHour: Double
    public var remainingMetabolismHours: Double {
        guard gramsPerHour > 0 else { return 0 }
        return totalRemainingGrams / gramsPerHour
    }
    public var rowsNewestFirst: [SessionDrinkRemaining] { Array(rowsOldestFirst.reversed()) }

    public init(rowsOldestFirst: [SessionDrinkRemaining], gramsPerHour: Double) {
        self.rowsOldestFirst = rowsOldestFirst
        self.gramsPerHour = gramsPerHour
    }
}

public enum SessionMetabolism {
    public static func compute(
        drinks: [DrinkAlcoholSnapshot],
        bodyWeightKg: Double,
        r: Double,
        at: Date,
        beta: Double = AlcoholMath.eliminationRateBeta
    ) -> SessionMetabolismResult {
        var sorted = drinks
        sorted.sort { lhs, rhs in
            if lhs.loggedAt != rhs.loggedAt {
                return lhs.loggedAt < rhs.loggedAt
            }
            return lhs.id.uuidString < rhs.id.uuidString
        }

        let gramsPerHour = AlcoholMath.eliminationGramsPerHour(
            bodyWeightKg: bodyWeightKg,
            r: r,
            beta: beta
        )

        guard let first = sorted.first else {
            return SessionMetabolismResult(rowsOldestFirst: [], gramsPerHour: gramsPerHour)
        }

        var remaining = sorted.map { max(0, $0.alcoholGrams) }
        var t = first.loggedAt
        var i = 1
        while i < sorted.count {
            let next = sorted[i].loggedAt
            let end = min(next, at)
            if end > t {
                let dtHours = end.timeIntervalSince(t) / 3600
                applyBurn(gramsPerHour * max(0, dtHours), to: &remaining, onlyFirst: i)
                t = end
            }
            if next > at { break }
            i += 1
            t = max(t, next)
        }
        if at > t {
            let dtHours = at.timeIntervalSince(t) / 3600
            applyBurn(gramsPerHour * max(0, dtHours), to: &remaining, onlyFirst: i)
        }

        let rows = zip(sorted, remaining).map { drink, rem in
            let original = max(0, drink.alcoholGrams)
            return SessionDrinkRemaining(
                id: drink.id,
                loggedAt: drink.loggedAt,
                name: drink.name,
                originalGrams: original,
                remainingGrams: rem
            )
        }

        return SessionMetabolismResult(rowsOldestFirst: rows, gramsPerHour: gramsPerHour)
    }

    /// Blood-alcohol estimate (g/dL) from the grams still remaining at `at`.
    ///
    /// Elimination only runs while there is alcohol to eliminate, so soft drinks and
    /// already-cleared gaps between drinks never reduce the estimate of a later drink.
    public static func estimatedBACgPerDl(
        drinks: [DrinkAlcoholSnapshot],
        bodyWeightKg: Double,
        r: Double,
        at: Date,
        beta: Double = AlcoholMath.eliminationRateBeta
    ) -> Double {
        let result = compute(drinks: drinks, bodyWeightKg: bodyWeightKg, r: r, at: at, beta: beta)
        return AlcoholMath.estimatedBACgPerDl(
            alcoholGrams: result.totalRemainingGrams,
            bodyWeightKg: bodyWeightKg,
            r: r,
            hoursElapsed: 0,
            beta: beta
        )
    }

    private static func applyBurn(_ burn: Double, to remaining: inout [Double], onlyFirst: Int) {
        var left = burn
        let end = min(onlyFirst, remaining.count)
        for i in 0..<end {
            guard left > 0 else { return }
            let take = min(remaining[i], left)
            remaining[i] -= take
            left -= take
        }
    }
}
