import Testing
@testable import BeerCoasterCore

struct DrinkNameTests {
    @Test func renamedPresetIsShownAsTyped() {
        let drink = DrinkType(name: "Augustiner", abvPercent: 5.2, volumeMl: 500, isPreset: true, sortOrder: 0)
        #expect(drink.displayName == "Augustiner")
        #expect(drink.inlineName == "Augustiner")
    }

    @Test func customDrinkIsNeverTranslated() {
        let drink = DrinkType(name: "Beer", abvPercent: 5, volumeMl: 500, isPreset: false, sortOrder: 0)
        #expect(drink.displayName == "Beer")
        #expect(drink.inlineName == "Beer")
    }

    @Test func everySeededPresetHasALocalizedName() {
        for preset in PresetSeeder.presets {
            #expect(PresetName.localized(preset.name) != nil)
        }
    }
}
