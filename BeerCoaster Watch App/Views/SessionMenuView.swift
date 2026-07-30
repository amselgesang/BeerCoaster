import SwiftUI
import SwiftData
import BeerCoasterCore

struct SessionMenuView: View {
    @Environment(\.dismiss) private var dismiss
    let store: NightStore
    @Binding var now: Date
    @Binding var flashMessage: String?
    @Query private var profiles: [UserProfile]

    var body: some View {
        List {
            Button("Undo last drink") {
                store.undoLastLog()
                flashMessage = nil
                now = Date()
            }
            Button("End night", role: .destructive) {
                store.endNight()
                flashMessage = nil
                now = Date()
                dismiss()
            }
            NavigationLink("Disclaimer") {
                DisclaimerView()
            }
            if let profile = profiles.first {
                Section("Profile") {
                    Text("Weight \(Int(profile.bodyWeightKg)) kg")
                    Text(profile.sex.displayName)
                    Text("Edit weight and sex on iPhone.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Session")
    }
}
