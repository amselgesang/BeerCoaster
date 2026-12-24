import SwiftUI
import SwiftData
import BeerCoasterCore

/// All drinks as large tiles. Shown as the first screen of a new night, and from "Other Drink".
struct DrinkPickerView: View {
    @Query(
        filter: #Predicate<DrinkType> { $0.deletedAt == nil },
        sort: \DrinkType.sortOrder
    ) private var drinks: [DrinkType]

    let onPick: (DrinkType) -> Void

    private let columns = [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(drinks, id: \.id) { drink in
                    Button {
                        onPick(drink)
                    } label: {
                        VStack(spacing: 2) {
                            Image(systemName: drink.symbolName)
                                .font(.title3)
                                .foregroundStyle(drink.symbolColor)
                                .accessibilityHidden(true)
                            Text(drink.displayName)
                                .font(.headline)
                            Text(drink.detailLabel)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 4)
                        .frame(maxWidth: .infinity, minHeight: 70)
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 20))
                        .contentShape(RoundedRectangle(cornerRadius: 20))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("drink.\(drink.name)")
                }
            }
        }
        .navigationTitle("Drinks")
    }
}
