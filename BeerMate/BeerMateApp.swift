//
//  BeerMateApp.swift
//  BeerMate
//

import SwiftUI
import SwiftData
import BeerMateCore

@main
struct BeerMateApp: App {
    private let container: ModelContainer

    init() {
        do {
            let container = try SharedStore.makeContainer()
            try SharedStore.migrateLegacyStoreIfNeeded(into: container)
            self.container = container
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(Color(red: 0.91, green: 0.66, blue: 0.22))
        }
        .modelContainer(container)
    }
}
