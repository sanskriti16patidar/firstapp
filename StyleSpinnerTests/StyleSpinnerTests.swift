//
//  StyleSpinnerTests.swift
//  StyleSpinnerTests
//
//  Unit tests verifying wheel slice math (CW & CCW), option guardrails,
//  lookbook recipes, saved looks persistence, and UserDefaults persistence.
//

import Foundation
import Testing
@testable import StyleSpinner

@MainActor
struct StyleSpinnerTests {

    private func makeIsolatedStore() -> (store: StyleStore, suiteName: String) {
        let suiteName = "StyleSpinnerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defaults.removePersistentDomain(forName: suiteName)
        return (StyleStore(userDefaults: defaults), suiteName)
    }

    @Test func winningSliceIndexMatchesClockwiseWheelRotation() {
        // 4 equal 90° slices:
        // Slice 0: 12–3 o'clock, Slice 1: 3–6, Slice 2: 6–9, Slice 3: 9–12.
        #expect(StyleStore.winningSliceIndex(forRotation: 45, sliceCount: 4) == 3)
        #expect(StyleStore.winningSliceIndex(forRotation: 135, sliceCount: 4) == 2)
        #expect(StyleStore.winningSliceIndex(forRotation: 225, sliceCount: 4) == 1)
        #expect(StyleStore.winningSliceIndex(forRotation: 315, sliceCount: 4) == 0)

        // Multi-turn rotation (5 full spins + 45°) should produce the same result as 45°.
        #expect(StyleStore.winningSliceIndex(forRotation: 1845, sliceCount: 4) == 3)

        // Counter-clockwise (negative) flick rotations should also resolve cleanly.
        #expect(StyleStore.winningSliceIndex(forRotation: -45, sliceCount: 4) == 0)
        #expect(StyleStore.winningSliceIndex(forRotation: -765, sliceCount: 4) == 0)
    }

    @Test func addOptionAndPreventDuplicates() {
        let (store, suiteName) = makeIsolatedStore()
        defer { UserDefaults.standard.removePersistentDomain(forName: suiteName) }

        let initialCount = store.currentOptions.count
        #expect(store.addOption(title: "  Linen Tailoring  "))
        #expect(store.currentOptions.count == initialCount + 1)
        #expect(store.currentOptions.last?.title == "Linen Tailoring")

        // Duplicate (case-insensitive) and empty additions should be rejected.
        #expect(!store.addOption(title: "linen tailoring"))
        #expect(!store.addOption(title: "   "))
    }

    @Test func guardrailsKeepAtLeastTwoActiveOptions() {
        let (store, suiteName) = makeIsolatedStore()
        defer { UserDefaults.standard.removePersistentDomain(forName: suiteName) }

        // Disable options down to 2 active items.
        while store.activeOptions.count > 2 {
            if let option = store.activeOptions.first {
                store.toggleOption(option)
            }
        }
        #expect(store.activeOptions.count == 2)

        // Trying to disable a third-to-last active option must be blocked.
        if let protectedOption = store.activeOptions.first {
            store.toggleOption(protectedOption)
            #expect(store.activeOptions.count == 2)

            // Trying to delete one of the last 2 active options must also be blocked.
            store.deleteOption(protectedOption)
            #expect(store.activeOptions.count == 2)
        }
    }

    @Test func customEditsPersistAcrossStoreInstancesAndResetRestoresDefaults() {
        let suiteName = "StyleSpinnerTests.Persistence.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store1 = StyleStore(userDefaults: defaults)
        #expect(store1.addOption(title: "Monochrome Trench"))

        // Reload in a fresh store backed by the same UserDefaults suite.
        let store2 = StyleStore(userDefaults: defaults)
        #expect(store2.currentOptions.contains(where: { $0.title == "Monochrome Trench" }))

        store2.resetPresets()
        #expect(!store2.currentOptions.contains(where: { $0.title == "Monochrome Trench" }))
        #expect(store2.currentOptions.count == StylePresets.defaults(for: .dailyOutfit).count)
    }

    @Test func tripleResultAndSavedLooksPersistWithValidSynergyScore() {
        let suiteName = "StyleSpinnerTests.Vault.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store1 = StyleStore(userDefaults: defaults)
        let outfit = StylePresets.defaults(for: .dailyOutfit)[0]
        let vibe = StylePresets.defaults(for: .vibe)[0]
        let palette = StylePresets.defaults(for: .colorPalette)[0]

        store1.applyTripleResult(outfit: outfit, vibe: vibe, palette: palette)
        let combo = store1.currentTripleCombo
        #expect(combo != nil)
        #expect(store1.totalSpins == 1)
        #expect(store1.spinStreak == 1)

        if let combo {
            #expect((88...99).contains(combo.matchScore))
            store1.saveLook(combo)
            #expect(store1.isLookSaved(combo))
        }

        // Reload in a new store to verify SavedLooks + spin stats persistence.
        let store2 = StyleStore(userDefaults: defaults)
        #expect(store2.savedLooks.count == 1)
        #expect(store2.totalSpins == 1)
        #expect(store2.spinStreak == 1)

        let recipe = OutfitRecipe.generate(for: outfit, category: .dailyOutfit)
        #expect(!recipe.keyPiece.isEmpty)
        #expect(!recipe.footwear.isEmpty)
    }
}
