//
//  DrinkTypesView.swift
//  BeerCoaster
//

import SwiftUI
import SwiftData
import BeerCoasterCore

struct DrinkTypesView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var syncService: SyncService

    @Query(
        filter: #Predicate<DrinkType> { $0.deletedAt == nil },
        sort: \DrinkType.sortOrder
    ) private var drinkTypes: [DrinkType]

    @State private var editingType: DrinkType?
    @State private var isAddingNew = false

    private var nextSortOrder: Int {
        (drinkTypes.map(\.sortOrder).max() ?? -1) + 1
    }

    var body: some View {
        NavigationStack {
            Group {
                if drinkTypes.isEmpty {
                    ContentUnavailableView(
                        "No drink types",
                        systemImage: "list.bullet",
                        description: Text("Add one to get started.")
                    )
                } else {
                    List {
                        ForEach(drinkTypes) { type in
                            Button {
                                editingType = type
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(type.name)
                                        .foregroundStyle(.primary)
                                    Text("\(formatted(type.volumeMl)) ml · \(formatted(type.abvPercent))% ABV")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("Drinks")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isAddingNew = true
                    } label: {
                        Label("Add drink type", systemImage: "plus")
                    }
                }
            }
            .sheet(item: $editingType) { type in
                DrinkTypeEditView(drinkType: type)
            }
            .sheet(isPresented: $isAddingNew) {
                DrinkTypeEditView(nextSortOrder: nextSortOrder)
            }
        }
    }

    private func formatted(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0
            ? String(Int(value))
            : String(format: "%.1f", value)
    }

    private func delete(at offsets: IndexSet) {
        let now = Date.now
        for index in offsets {
            let type = drinkTypes[index]
            type.deletedAt = now
            type.updatedAt = now
        }
        try? modelContext.save()
        syncService.enqueueOutbound()
    }
}

#Preview {
    DrinkTypesView()
        .modelContainer(for: [UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self], inMemory: true)
        .environmentObject(SyncService())
}
