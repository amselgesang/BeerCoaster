import SwiftUI
import SwiftData
import BeerCoasterCore

struct SessionDrinksView: View {
    @Environment(\.dismiss) private var dismiss
    /// Includes deleted types, so a drink that was removed on the iPhone keeps its name here.
    @Query private var drinkTypes: [DrinkType]
    @State private var isConfirmingEnd = false

    let store: NightStore
    @Binding var now: Date
    let onEndNight: () -> Void

    var body: some View {
        List {
            if let status = store.status(at: now, drinkTypes: drinkTypes) {
                Section {
                    ForEach(status.metabolism.rowsNewestFirst, id: \.id) { row in
                        drinkRow(row)
                    }
                } footer: {
                    Text("Remaining grams are an estimate.")
                }
            }
            Section {
                Button("Undo Last Drink", systemImage: "arrow.uturn.backward", action: undo)
                NavigationLink(value: NightRoute.info) {
                    Label("About the Estimate", systemImage: "info.circle")
                }
                .accessibilityIdentifier("drinks.info")
            }
            Section {
                Button("End Night", systemImage: "moon.zzz", role: .destructive) {
                    isConfirmingEnd = true
                }
                .accessibilityIdentifier("drinks.end")
            }
        }
        .navigationTitle("\(store.tonightDrinkCount) drinks")
        .onAppear { now = Date() }
        .confirmationDialog("End the night?", isPresented: $isConfirmingEnd, titleVisibility: .visible) {
            Button("End Night", role: .destructive) {
                store.endNight()
                now = Date()
                onEndNight()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The next drink starts a new night, and the estimate starts again from zero.")
        }
    }

    private func drinkRow(_ row: SessionDrinkRemaining) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(row.name)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Text(row.loggedAt, style: .time)
                    .foregroundStyle(.secondary)
            }
            if row.originalGrams > 0 {
                HStack(spacing: 8) {
                    ProgressView(value: min(1, max(0, row.fractionRemaining)))
                        .tint(.accentAmber)
                        .accessibilityHidden(true)
                    Text("\(row.remainingGrams.formatted(.number.precision(.fractionLength(0)))) g left")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize()
                }
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }

    private func undo() {
        store.undoLastLog()
        now = Date()
        if store.tonightDrinkCount == 0 { dismiss() }
    }
}
