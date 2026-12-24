import Foundation
import BeerCoasterCore

enum DurationFormat {
    static func clearLabel(hours: Double) -> String {
        switch ClearTime(hours: hours) {
        case .cleared:
            return String(localized: "Estimated clear")
        case .minutes(let minutes):
            return String(localized: "Clear in ~\(minutes) min")
        case .hours(let hours):
            let value = hours.formatted(.number.precision(.fractionLength(0...1)))
            return String(localized: "Clear in ~\(value) h")
        }
    }
}
