import SwiftUI

struct DisclaimerView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Disclaimer")
                    .font(.headline)
                Text("BeerCoaster’s alcohol level is an estimate derived from logged drinks and a simplified model. It is not medical advice, not a clinical BAC measurement, and not for legal use (including driving decisions).")
                Text("Food, medications, health, pace, and metabolism can make the real value higher or lower than shown.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("Disclaimer")
    }
}
