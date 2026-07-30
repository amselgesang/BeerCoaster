//
//  ContentView.swift
//  BeerCoaster
//

import SwiftUI
import SwiftData
import BeerCoasterCore

struct ContentView: View {
    var body: some View {
        TabView {
            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar") }
            DrinkTypesView()
                .tabItem { Label("Drinks", systemImage: "list.bullet") }
            ProfileEditView()
                .tabItem { Label("Profile", systemImage: "person") }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self], inMemory: true)
        .environmentObject(SyncService())
}
