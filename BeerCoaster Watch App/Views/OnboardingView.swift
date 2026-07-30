import SwiftUI
import SwiftData
import BeerCoasterCore

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var weightKg: Double = 75
    @State private var sex: Sex = .male

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    Text("Weight \(Int(weightKg)) kg")
                    Slider(value: $weightKg, in: 40...150, step: 1)
                    Picker("Sex", selection: $sex) {
                        ForEach(Sex.allCases) { s in
                            Text(s.displayName).tag(s)
                        }
                    }
                }
                Section {
                    Text("Estimates are not medical or legal advice.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    NavigationLink("Read disclaimer") {
                        DisclaimerView()
                    }
                    Button("Accept & Continue") {
                        accept()
                    }
                }
            }
            .navigationTitle("BeerCoaster")
        }
    }

    private func accept() {
        let existing = (try? modelContext.fetch(FetchDescriptor<UserProfile>()))?.first
        if let existing {
            existing.bodyWeightKg = weightKg
            existing.sex = sex
            existing.disclaimerAcceptedAt = .now
        } else {
            modelContext.insert(UserProfile(bodyWeightKg: weightKg, sex: sex, disclaimerAcceptedAt: .now))
        }
        try? modelContext.save()
    }
}
