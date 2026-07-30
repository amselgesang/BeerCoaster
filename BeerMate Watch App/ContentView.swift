//
//  ContentView.swift
//  BeerMate Watch App
//
//  Created by Tamas Marton on 29.07.26.
//

import SwiftUI
import SwiftData
import BeerMateCore

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    var body: some View {
        Group {
            if let profile = profiles.first, profile.disclaimerAcceptedAt != nil {
                TonightView()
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
    ContentView()
        .modelContainer(for: [UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self], inMemory: true)
}
