import SwiftUI
import SwiftData
import BeerMateCore

struct SessionDrinksView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DrinkType.sortOrder) private var drinkTypes: [DrinkType]
    @Binding var now: Date

    private var store: NightStore { NightStore(context: modelContext) }

    var body: some View {
        let meta = currentMetabolism()
        List {
            Section {
                Text("Remaining is an estimate")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                if let meta {
                    Text(DurationFormat.metabolismClearLabel(hours: meta.remainingMetabolismHours))
                        .font(.caption)
                }
                NavigationLink("Disclaimer") {
                    DisclaimerView()
                }
            }
            Section("Drinks") {
                if let meta {
                    ForEach(meta.rowsNewestFirst, id: \.id) { row in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(row.loggedAt, style: .time)
                                Text(row.name)
                                Spacer()
                            }
                            .font(.caption)
                            Text(String(format: "%.1f → %.1f g", row.originalGrams, row.remainingGrams))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            ProgressView(value: row.fractionRemaining)
                        }
                    }
                } else {
                    Text("No drinks yet")
                        .font(.caption2)
                }
            }
        }
        .navigationTitle("Session drinks")
        .onAppear { now = Date() }
    }

    private func currentMetabolism() -> SessionMetabolismResult? {
        guard let session = store.activeSession(), let profile = store.profile(), !session.logs.isEmpty else { return nil }
        let typesById = Dictionary(uniqueKeysWithValues: drinkTypes.map { ($0.id, $0) })
        let snapshots = session.logs.map { log in
            DrinkAlcoholSnapshot(
                id: log.id,
                loggedAt: log.loggedAt,
                alcoholGrams: log.alcoholGrams,
                name: typesById[log.drinkTypeId]?.name ?? "Drink"
            )
        }
        return SessionMetabolism.compute(
            drinks: snapshots,
            bodyWeightKg: profile.bodyWeightKg,
            r: profile.sex.distributionRatio,
            at: now
        )
    }
}
