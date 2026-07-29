import Testing
@testable import BeerMate_Watch_App

struct DurationFormatTests {
    @Test func clearWhenZero() {
        #expect(DurationFormat.metabolismClearLabel(hours: 0) == "Clear")
        #expect(DurationFormat.metabolismClearLabel(hours: 0.001) == "Clear")
    }

    @Test func minutesOnlyUnderOneHour() {
        #expect(DurationFormat.metabolismClearLabel(hours: 0.5) == "~30m to clear")
    }

    @Test func hoursAndMinutes() {
        #expect(DurationFormat.metabolismClearLabel(hours: 2 + 10.0/60.0) == "~2h 10m to clear")
    }
}
