import Foundation

struct DrinkAlcoholSnapshot: Equatable {
    let id: UUID
    let loggedAt: Date
    let alcoholGrams: Double
    let name: String
}

struct SessionDrinkRemaining: Equatable {
    let id: UUID
    let loggedAt: Date
    let name: String
    let originalGrams: Double
    let remainingGrams: Double
    var fractionRemaining: Double { originalGrams > 0 ? remainingGrams / originalGrams : 0 }
}

struct SessionMetabolismResult: Equatable {
    let rowsOldestFirst: [SessionDrinkRemaining]
    var totalRemainingGrams: Double { rowsOldestFirst.reduce(0) { $0 + $1.remainingGrams } }
    let gramsPerHour: Double
    var remainingMetabolismHours: Double {
        guard gramsPerHour > 0 else { return 0 }
        return totalRemainingGrams / gramsPerHour
    }
    var rowsNewestFirst: [SessionDrinkRemaining] { Array(rowsOldestFirst.reversed()) }
}

enum SessionMetabolism {
    static func compute(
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
