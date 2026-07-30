//
//  ProfileEditView.swift
//  BeerCoaster
//

import SwiftUI
import SwiftData
import BeerCoasterCore

struct ProfileEditView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var syncService: SyncService

    @Query private var profiles: [UserProfile]

    @State private var weightKg: Double = 75
    @State private var sex: Sex = .male
    @State private var didLoad = false
    @State private var showSavedConfirmation = false

    private var profile: UserProfile? { profiles.first }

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
                    Text("Weight and sex feed the alcohol estimate. This is not medical advice.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Section {
                    Button("Save") { save() }
                }
            }
            .navigationTitle("Profile")
            .onAppear(perform: loadIfNeeded)
            .alert("Profile saved", isPresented: $showSavedConfirmation) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func loadIfNeeded() {
        guard !didLoad else { return }
        didLoad = true
        if let profile {
            weightKg = profile.bodyWeightKg
            sex = profile.sex
        }
    }

    private func save() {
        let now = Date.now
        if let profile {
            profile.bodyWeightKg = weightKg
            profile.sex = sex
            profile.updatedAt = now
        } else {
            modelContext.insert(
                UserProfile(bodyWeightKg: weightKg, sex: sex, disclaimerAcceptedAt: nil, updatedAt: now)
            )
        }
        try? modelContext.save()
        syncService.enqueueOutbound()
        showSavedConfirmation = true
    }
}

#Preview {
    ProfileEditView()
        .modelContainer(for: [UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self], inMemory: true)
        .environmentObject(SyncService())
}
