import SwiftUI
import BeerCoasterCore

extension DrinkType {
    /// Icon picked by strength, so drinks added on the iPhone get a sensible one too.
    var symbolName: String {
        switch abvPercent {
        case ..<0.5: return "waterbottle.fill"
        case ..<9: return "mug.fill"
        case ..<20: return "wineglass.fill"
        default: return "drop.fill"
        }
    }

    var symbolColor: Color {
        abvPercent < 0.5 ? .cyan : .accentAmber
    }

    var detailLabel: String {
        let volume = volumeMl.formatted(.number.precision(.fractionLength(0)))
        let abv = abvPercent.formatted(.number.precision(.fractionLength(0...1)))
        return String(localized: "\(volume) ml · \(abv)%")
    }
}

extension Color {
    static let accentAmber = Color(red: 0.95, green: 0.71, blue: 0.27)
}
