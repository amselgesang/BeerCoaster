import Foundation
import Testing
import BeerCoasterCore

struct StatsQueryTests {
    let cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(secondsFromGMT: 0)!
        c.firstWeekday = 2 // Monday
        return c
    }()

    @Test func rollingWeekIsSevenDaysBack() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let w = StatsQuery.window(scope: .week, mode: .rolling, now: now, calendar: cal)
        #expect(w.end == now)
        #expect(abs(w.end.timeIntervalSince(w.start) - 7 * 24 * 3600) < 0.001)
    }

    @Test func summarizeIncludesActiveNightByTimestamp() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let w = StatsQuery.window(scope: .week, mode: .rolling, now: now, calendar: cal)
        let inside = w.start.addingTimeInterval(3600)
        let outside = w.start.addingTimeInterval(-3600)
        let summary = StatsQuery.summarize(
            logs: [
                (inside, 10),
                (outside, 99),
                (inside, 5)
            ],
            window: w,
            calendar: cal
        )
        #expect(summary.totalGrams == 15)
        #expect(summary.drinkCount == 2)
        #expect(summary.daily.map(\.grams).reduce(0, +) == 15)
    }

    @Test func calendarMonthContainsFirstOfMonth() {
        var comps = DateComponents(year: 2026, month: 1, day: 15, hour: 12)
        let now = cal.date(from: comps)!
        let w = StatsQuery.window(scope: .month, mode: .calendar, now: now, calendar: cal)
        comps = DateComponents(year: 2026, month: 1, day: 1)
        let expectedStart = cal.date(from: comps)!
        #expect(w.start == expectedStart)
        comps = DateComponents(year: 2026, month: 2, day: 1)
        #expect(w.end == cal.date(from: comps)!)
    }
}
