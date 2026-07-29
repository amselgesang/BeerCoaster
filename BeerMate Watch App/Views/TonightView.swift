import Combine
import SwiftUI
import SwiftData

struct TonightView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DrinkType.sortOrder) private var drinks: [DrinkType]
    @State private var now = Date()
    @State private var flashMessage: String?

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
                        }
                    }
                    .listRowBackground(Color.clear)
                }

                Section("Log") {
                    ForEach(drinks, id: \.id) { drink in
                        Button {
                            store.log(drink: drink)
                            flashMessage = drink.name
                            now = Date()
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
                        SessionMenuView(now: $now)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .onAppear { now = Date() }
            .onReceive(Timer.publish(every: 30, on: .main, in: .common).autoconnect()) { date in
                if store.activeSession() != nil {
                    now = date
                }
            }
        }
    }
}
