import Foundation

/// Time until the logged alcohol is estimated to be gone, rounded for a glance.
///
/// Always rounds **up**, so the display never promises an earlier time than the model gives.
public enum ClearTime: Equatable {
    case cleared
    /// Under an hour, in 5-minute steps.
    case minutes(Int)
    /// An hour or more, in half-hour steps.
    case hours(Double)

    public init(hours: Double) {
        if hours < 0.01 {
            self = .cleared
            return
        }
        // The small tolerance keeps floating-point noise from pushing an exact step up to the next one.
        let minutes = Int((hours * 60 / 5 - 1e-6).rounded(.up)) * 5
        if minutes < 60 {
            self = .minutes(minutes)
        } else {
            self = .hours((hours * 2 - 1e-6).rounded(.up) / 2)
        }
    }
}
