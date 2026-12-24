import SwiftUI
import SwiftData
import BeerCoasterCore

struct DisclaimerView: View {
    @Query private var profiles: [UserProfile]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("This is an estimate from the drinks you log and a simplified model. It is not a measurement.")
                Text("Never use it to decide whether you can drive.")
                    .font(.headline)
                    .foregroundStyle(Color.accentAmber)
                Text("Food, medications, health, pace, and metabolism can make the real value higher or lower than shown.")
                Text("It is not medical or legal advice.")
                if let profile = profiles.first, profile.disclaimerAcceptedAt != nil {
                    Divider()
                    Text("Weight \(Int(profile.bodyWeightKg)) kg")
                    Text(profile.sex.displayName)
                    Text("Edit weight and sex on iPhone.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
        }
        .navigationTitle("Estimate")
    }
}
