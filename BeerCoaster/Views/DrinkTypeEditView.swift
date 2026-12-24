//
//  DrinkTypeEditView.swift
//  BeerCoaster
//

import SwiftUI
import SwiftData
import BeerCoasterCore

struct DrinkTypeEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var syncService: SyncService

    private let drinkType: DrinkType?
    private let nextSortOrder: Int

    @State private var name: String
    @State private var abvPercent: Double
    @State private var volumeMl: Double

    init(drinkType: DrinkType) {
        self.drinkType = drinkType
        self.nextSortOrder = drinkType.sortOrder
        _name = State(initialValue: drinkType.displayName)
        _abvPercent = State(initialValue: drinkType.abvPercent)
        _volumeMl = State(initialValue: drinkType.volumeMl)
    }

    init(nextSortOrder: Int) {
        self.drinkType = nil
        self.nextSortOrder = nextSortOrder
        _name = State(initialValue: "")
        _abvPercent = State(initialValue: 5)
        _volumeMl = State(initialValue: 500)
    }

    private var isNameValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Name", text: $name)
                    HStack {
                        Text("ABV %")
                        Spacer()
                        TextField("ABV %", value: $abvPercent, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    HStack {
                        Text("Volume (ml)")
                        Spacer()
                        TextField("Volume (ml)", value: $volumeMl, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
            .navigationTitle(drinkType == nil ? "New Drink" : "Edit Drink")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!isNameValid)
                }
            }
        }
    }

    private func save() {
        let now = Date.now
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if let drinkType {
            // Keep the stored preset name unless it was really changed, so it still follows the language.
            if trimmedName != drinkType.displayName {
                drinkType.name = trimmedName
            }
            drinkType.abvPercent = abvPercent
            drinkType.volumeMl = volumeMl
            drinkType.updatedAt = now
        } else {
            modelContext.insert(
                DrinkType(
                    name: trimmedName,
                    abvPercent: abvPercent,
                    volumeMl: volumeMl,
                    isPreset: false,
                    sortOrder: nextSortOrder,
                    updatedAt: now
                )
            )
        }
        try? modelContext.save()
        syncService.enqueueOutbound()
        dismiss()
    }
}

#Preview {
    DrinkTypeEditView(nextSortOrder: 0)
        .modelContainer(for: [UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self], inMemory: true)
        .environmentObject(SyncService())
}
