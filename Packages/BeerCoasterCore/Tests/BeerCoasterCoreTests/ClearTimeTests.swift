import Testing
import BeerCoasterCore

struct ClearTimeTests {
    @Test func clearedWhenNothingIsLeft() {
        #expect(ClearTime(hours: 0) == .cleared)
        #expect(ClearTime(hours: 0.001) == .cleared)
    }

    @Test func roundsUpToFiveMinutesUnderAnHour() {
        #expect(ClearTime(hours: 0.5) == .minutes(30))
        #expect(ClearTime(hours: 31.0 / 60) == .minutes(35))
    }

    @Test func roundsUpToHalfHours() {
        #expect(ClearTime(hours: 58.0 / 60) == .hours(1))
        #expect(ClearTime(hours: 2) == .hours(2))
        #expect(ClearTime(hours: 2 + 10.0 / 60) == .hours(2.5))
        #expect(ClearTime(hours: 3.57) == .hours(4))
    }

    @Test func perMilleIsTenTimesPercent() {
        #expect(abs(AlcoholMath.perMille(fromGramsPerDl: 0.05) - 0.5) < 0.0001)
    }
}
