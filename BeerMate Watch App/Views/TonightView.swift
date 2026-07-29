import Combine
import SwiftUI
import SwiftData
#if os(watchOS)
import WatchKit
#endif

struct TonightView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DrinkType.sortOrder) private var drinks: [DrinkType]
    @Query(filter: #Predicate<DrinkingSession> { $0.endedAt == nil }, sort: \DrinkingSession.startedAt, order: .reverse)
    private var activeSessions: [DrinkingSession]
    @State private var now = Date()
    @State private var flashMessage: String?
    @State private var flashToken = 0

    private var store: NightStore { NightStore(context: modelContext) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(format: "%.2f", store.currentEstimate(at: now)))
                            .font(.largeTitle.monospacedDigit())
                        Text("Estimate %")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        if store.tonightDrinkCount == 0 {
                            Text("Tap a drink to start the night")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        } else {
                            Text("\(store.tonightDrinkCount) drinks · \(Int(store.tonightAlcoholGrams.rounded())) g tonight")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            if let meta = metabolism(at: now) {
                                Text(DurationFormat.metabolismClearLabel(hours: meta.remainingMetabolismHours))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                NavigationLink {
                                    SessionDrinksView(now: $now)
                                } label: {
                                    Text("\(store.tonightDrinkCount) drinks · \(String(format: "%.1f", meta.totalRemainingGrams)) g left")
                                        .font(.caption2)
                                }
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                }

                Section("Log") {
                    ForEach(drinks, id: \.id) { drink in
                        Button {
                            store.log(drink: drink)
                            flashToken += 1
                            flashMessage = drink.name
                            now = Date()
                            #if os(watchOS)
                            WKInterfaceDevice.current().play(.click)
                            #endif
                        } label: {
                            HStack {
                                Text(drink.name)
                                Spacer()
                                Text("\(Int(drink.volumeMl)) ml · \(Int(drink.abvPercent))%")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                if let flashMessage {
                    Section {
                        Text("Logged \(flashMessage)")
                            .font(.caption2)
                    }
                }
            }
            .navigationTitle("Tonight")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SessionMenuView(now: $now, flashMessage: $flashMessage)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .onAppear { now = Date() }
            .task(id: flashToken) {
                guard flashMessage != nil else { return }
                do {
                    try await Task.sleep(for: .seconds(2))
                } catch {
                    return
                }
                guard !Task.isCancelled else { return }
                flashMessage = nil
            }
            .onReceive(Timer.publish(every: 180, on: .main, in: .common).autoconnect()) { date in
                if !activeSessions.isEmpty {
                    now = date
                }
            }
        }
    }

    private func metabolism(at date: Date) -> SessionMetabolismResult? {
        guard let session = store.activeSession(), let profile = store.profile(), !session.logs.isEmpty else { return nil }
        let typesById = Dictionary(uniqueKeysWithValues: drinks.map { ($0.id, $0) })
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
            at: date
        )
    }
}
