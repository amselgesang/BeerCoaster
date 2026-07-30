import Foundation

public enum StatsScope {
    case week
    case month
}

public enum StatsWindowMode {
    case calendar
    case rolling
}

public struct StatsWindow: Equatable {
    public let start: Date
    public let end: Date
}

public struct DailyGrams: Equatable {
    public let dayStart: Date
    public let grams: Double
    public let drinkCount: Int
}

public struct StatsSummary: Equatable {
    public let totalGrams: Double
    public let drinkCount: Int
    public let daily: [DailyGrams]
}

public enum StatsQuery {
    public static func window(
        scope: StatsScope,
        mode: StatsWindowMode,
        now: Date,
        calendar: Calendar = .current
    ) -> StatsWindow {
        switch (scope, mode) {
        case (.week, .rolling):
            return StatsWindow(
                start: now.addingTimeInterval(-7 * 24 * 60 * 60),
                end: now
            )
        case (.month, .rolling):
            return StatsWindow(
                start: now.addingTimeInterval(-30 * 24 * 60 * 60),
                end: now
            )
        case (.week, .calendar):
            let interval = calendar.dateInterval(of: .weekOfYear, for: now)!
            return StatsWindow(start: interval.start, end: interval.end)
        case (.month, .calendar):
            let interval = calendar.dateInterval(of: .month, for: now)!
            return StatsWindow(start: interval.start, end: interval.end)
        }
    }

    public static func summarize(
        logs: [(loggedAt: Date, alcoholGrams: Double)],
        window: StatsWindow,
        calendar: Calendar = .current
    ) -> StatsSummary {
        let included = logs.filter {
            $0.loggedAt >= window.start && $0.loggedAt < window.end
        }
        let grouped = Dictionary(grouping: included) {
            calendar.startOfDay(for: $0.loggedAt)
        }
        let daily = grouped.map { dayStart, logs in
            DailyGrams(
                dayStart: dayStart,
                grams: logs.reduce(0) { $0 + $1.alcoholGrams },
                drinkCount: logs.count
            )
        }.sorted { $0.dayStart < $1.dayStart }

        return StatsSummary(
            totalGrams: included.reduce(0) { $0 + $1.alcoholGrams },
            drinkCount: included.count,
            daily: daily
        )
    }
}
