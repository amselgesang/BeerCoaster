//
//  ContentView.swift
//  BeerCoaster Watch App
//
//  Created by Tamas Marton on 29.07.26.
//

import SwiftUI
import SwiftData
import BeerCoasterCore

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    let store: NightStore

    var body: some View {
        Group {
            if let profile = profiles.first, profile.disclaimerAcceptedAt != nil {
                TonightView(store: store)
            } else {
                OnboardingView()
            }
        }
        .onAppear {
            PresetSeeder.seedIfNeeded(context: modelContext)
            try? modelContext.save()
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: UserProfile.self,
        DrinkType.self,
        DrinkingSession.self,
        DrinkLog.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    ContentView(store: NightStore(context: container.mainContext))
        .modelContainer(container)
}
