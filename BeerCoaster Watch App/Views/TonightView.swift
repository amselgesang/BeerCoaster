import SwiftUI
import SwiftData
import BeerCoasterCore
#if os(watchOS)
import WatchKit
#endif

struct TonightView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Query(
        filter: #Predicate<DrinkType> { $0.deletedAt == nil },
        sort: \DrinkType.sortOrder
    ) private var drinks: [DrinkType]
    @State private var now = Date()
    @State private var flashMessage: String?
    @State private var flashToken = 0

    let store: NightStore

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 180)) { context in
                let displayNow = max(now, context.date)
                List {
                    Section {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(String(format: "%.2f", store.currentEstimate(at: displayNow)))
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
                                if let meta = metabolism(at: displayNow) {
                                    Text(DurationFormat.metabolismClearLabel(hours: meta.remainingMetabolismHours))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    if store.currentEstimate(at: displayNow) == 0, meta.totalRemainingGrams > 0.05 {
                                        Text("Logged drinks still clearing")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    NavigationLink {
                                        SessionDrinksView(store: store, now: $now)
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
            }
            .navigationTitle("Tonight")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SessionMenuView(store: store, now: $now, flashMessage: $flashMessage)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .onAppear { now = Date() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { now = Date() }
            }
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
