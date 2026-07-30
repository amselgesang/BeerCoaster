//
//  BeerCoasterApp.swift
//  BeerCoaster Watch App
//
//  Created by Tamas Marton on 29.07.26.
//

import SwiftUI
import SwiftData
import BeerCoasterCore

@main
struct BeerCoasterApp: App {
    private let container: ModelContainer
    private let syncService: SyncService
    private let nightStore: NightStore

    init() {
        let syncService = SyncService()
        let container: ModelContainer
        do {
            container = try SharedStore.makeContainer()
            try SharedStore.migrateLegacyStoreIfNeeded(into: container)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
        self.container = container
        self.syncService = syncService
        let nightStore = NightStore(context: container.mainContext)
        self.nightStore = nightStore
        syncService.start(context: container.mainContext)
        nightStore.onDeleteDrinkLog = { [syncService] id in
            syncService.recordDeletedDrinkLog(id)
        }
        nightStore.onChange = { [syncService] in
            syncService.enqueueOutbound()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(store: nightStore)
                .tint(Color(red: 0.91, green: 0.66, blue: 0.22))
        }
        .modelContainer(container)
    }
}
