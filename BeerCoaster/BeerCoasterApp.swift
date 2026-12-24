//
//  BeerCoasterApp.swift
//  BeerCoaster
//

import SwiftUI
import SwiftData
import BeerCoasterCore

@main
struct BeerCoasterApp: App {
    private let container: ModelContainer
    private let syncService = SyncService()

    init() {
        do {
            let container = try SharedStore.makeContainer()
            try SharedStore.migrateLegacyStoreIfNeeded(into: container)
            self.container = container
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
        // Seed before the first sync so the iPhone never sends an empty catalog to the Watch.
        PresetSeeder.seedIfNeeded(context: container.mainContext)
        try? container.mainContext.save()
        syncService.start(context: container.mainContext)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(Color(red: 0.91, green: 0.66, blue: 0.22))
                .environmentObject(syncService)
        }
        .modelContainer(container)
    }
}
