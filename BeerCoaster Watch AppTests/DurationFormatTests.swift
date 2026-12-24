import Testing
@testable import BeerCoaster_Watch_App

/// Rounding is covered by `ClearTimeTests` in the package. These only check that each case has a
/// label of its own, so they pass in every test language.
struct DurationFormatTests {
    @Test func minutesAreShown() {
        #expect(DurationFormat.clearLabel(hours: 0.5).contains("30"))
    }

    @Test func hoursAreShown() {
        #expect(DurationFormat.clearLabel(hours: 2).contains("2"))
    }

    @Test func clearedHasNoNumber() {
        let hasNumber = DurationFormat.clearLabel(hours: 0).contains { $0.isNumber }
        #expect(!hasNumber)
    }
}
