import Foundation

enum DurationFormat {
    static func metabolismClearLabel(hours: Double) -> String {
        if hours < 0.01 { return "Clear" }
        let totalMinutes = Int((hours * 60.0).rounded())
        let h = totalMinutes / 60
        let m = totalMinutes % 60
        if h == 0 { return "Est. ~\(m)m left" }
        if m == 0 { return "Est. ~\(h)h left" }
        return "Est. ~\(h)h \(m)m left"
    }
}
