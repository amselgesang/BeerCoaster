//
//  StatsView.swift
//  BeerCoaster
//

import SwiftUI
import SwiftData
import Charts
import BeerCoasterCore

struct StatsView: View {
    @EnvironmentObject private var syncService: SyncService
    @Query(sort: \DrinkLog.loggedAt) private var logs: [DrinkLog]

    @State private var scope: StatsScope = .week
    @State private var mode: StatsWindowMode = .calendar

    private var summary: StatsSummary {
        let window = StatsQuery.window(scope: scope, mode: mode, now: Date(), calendar: .current)
        let entries = logs.map { (loggedAt: $0.loggedAt, alcoholGrams: $0.alcoholGrams) }
        return StatsQuery.summarize(logs: entries, window: window, calendar: .current)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Picker("Scope", selection: $scope) {
                    Text("Week").tag(StatsScope.week)
                    Text("Month").tag(StatsScope.month)
                }
                .pickerStyle(.segmented)

                Picker("Mode", selection: $mode) {
                    Text("Calendar").tag(StatsWindowMode.calendar)
                    Text("Rolling").tag(StatsWindowMode.rolling)
                }
                .pickerStyle(.segmented)

                if summary.drinkCount == 0 {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                        Text("No drinks logged in this period")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(summary.totalGrams.formatted(.number.precision(.fractionLength(1)))) g")
                            .font(.largeTitle.bold())
                        Text("\(summary.drinkCount) drinks")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Chart(summary.daily, id: \.dayStart) { day in
                        BarMark(
                            x: .value("Day", day.dayStart, unit: .day),
                            y: .value("Grams", day.grams)
                        )
                    }
                    .frame(height: 200)

                    Spacer()
                }
            }
            .padding()
            .navigationTitle("Stats")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        syncService.enqueueOutbound()
                    } label: {
                        Label("Sync now", systemImage: "arrow.triangle.2.circlepath")
                    }
                }
            }
        }
    }
}

#Preview {
    StatsView()
        .modelContainer(for: [UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self], inMemory: true)
        .environmentObject(SyncService())
}
