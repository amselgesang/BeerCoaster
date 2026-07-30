import SwiftUI
import SwiftData
import BeerMateCore

struct SessionMenuView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Binding var now: Date
    @Binding var flashMessage: String?
    @Query private var profiles: [UserProfile]
    @State private var editWeight: Double = 75
    @State private var editSex: Sex = .male

    private var store: NightStore { NightStore(context: modelContext) }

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
                    Text("Weight \(Int(editWeight)) kg")
                    Slider(value: $editWeight, in: 40...150, step: 1)
                    Picker("Sex", selection: $editSex) {
                        ForEach(Sex.allCases) { s in
                            Text(s.displayName).tag(s)
                        }
                    }
                    Button("Save profile") {
                        profile.bodyWeightKg = editWeight
                        profile.sex = editSex
                        try? modelContext.save()
                        now = Date()
                    }
                }
                .onAppear {
                    editWeight = profile.bodyWeightKg
                    editSex = profile.sex
                }
            }
        }
        .navigationTitle("Session")
    }
}
