//
//  StyleSpinnerTests.swift
//  StyleSpinnerTests
//
//  Unit tests verifying wheel slice math, option guardrails, 20 studio flat-lay assets,
//  modular restyling variations, Vision wardrobe photo pinning, and UserDefaults persistence.
//

import Foundation
import Testing
import UIKit
@testable import StyleSpinner

@MainActor
struct StyleSpinnerTests {

    private func makeIsolatedStore() -> (store: StyleStore, suiteName: String, closetDir: URL) {
        let suiteName = "StyleSpinnerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defaults.removePersistentDomain(forName: suiteName)
        let closetDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("StyleSpinnerClosetTests.\(UUID().uuidString)", isDirectory: true)
        return (StyleStore(userDefaults: defaults, closetDirectoryURL: closetDir), suiteName, closetDir)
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

        // Counter-clockwise flick rotations should also resolve cleanly.
        #expect(StyleStore.winningSliceIndex(forRotation: -45, sliceCount: 4) == 0)
    }

    @Test func addOptionAndPreventDuplicates() {
        let (store, suiteName, closetDir) = makeIsolatedStore()
        defer {
            UserDefaults.standard.removePersistentDomain(forName: suiteName)
            try? FileManager.default.removeItem(at: closetDir)
        }

        let initialCount = store.currentOptions.count
        #expect(store.addOption(title: "  Linen Tailoring  "))
        #expect(store.currentOptions.count == initialCount + 1)
        #expect(store.currentOptions.last?.title == "Linen Tailoring")

        // Duplicate (case-insensitive) and empty additions should be rejected.
        #expect(!store.addOption(title: "linen tailoring"))
        #expect(!store.addOption(title: "   "))
    }

    @Test func guardrailsKeepAtLeastTwoActiveOptions() {
        let (store, suiteName, closetDir) = makeIsolatedStore()
        defer {
            UserDefaults.standard.removePersistentDomain(forName: suiteName)
            try? FileManager.default.removeItem(at: closetDir)
        }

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
        let closetDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("StyleSpinnerClosetTests.\(UUID().uuidString)", isDirectory: true)
        defer {
            defaults.removePersistentDomain(forName: suiteName)
            try? FileManager.default.removeItem(at: closetDir)
        }

        let store1 = StyleStore(userDefaults: defaults, closetDirectoryURL: closetDir)
        #expect(store1.addOption(title: "Monochrome Trench"))

        // Reload in a fresh store backed by the same UserDefaults suite.
        let store2 = StyleStore(userDefaults: defaults, closetDirectoryURL: closetDir)
        #expect(store2.currentOptions.contains(where: { $0.title == "Monochrome Trench" }))

        store2.resetPresets()
        #expect(!store2.currentOptions.contains(where: { $0.title == "Monochrome Trench" }))
        #expect(store2.currentOptions.count == StylePresets.defaults(for: .dailyOutfit).count)
    }

    @Test func lookbookBoardsAndTodayCalendarPersist() {
        let suiteName = "StyleSpinnerTests.Lookbook.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let closetDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("StyleSpinnerClosetTests.\(UUID().uuidString)", isDirectory: true)
        defer {
            defaults.removePersistentDomain(forName: suiteName)
            try? FileManager.default.removeItem(at: closetDir)
        }

        let store1 = StyleStore(userDefaults: defaults, closetDirectoryURL: closetDir)
        let option = StylePresets.defaults(for: .dailyOutfit)[0]
        store1.currentPickByCategory[.dailyOutfit] = option

        let board = EditorialLookBoard.board(for: option, category: .dailyOutfit)
        #expect(board.pieces.count >= 4)
        #expect(!board.stylistNote.isEmpty)

        store1.toggleSaveCurrentBoard()
        store1.logCurrentPickForToday()
        #expect(store1.isCurrentPickSaved)
        #expect(store1.isCurrentPickLoggedToday)

        let store2 = StyleStore(userDefaults: defaults, closetDirectoryURL: closetDir)
        #expect(store2.savedBoards.count == 1)
        #expect(store2.loggedLook(for: .now)?.title == option.title)
    }

    @Test func wardrobeCutoutImportAndBoardPinningPersist() async {
        let (store, suiteName, closetDir) = makeIsolatedStore()
        defer {
            UserDefaults.standard.removePersistentDomain(forName: suiteName)
            try? FileManager.default.removeItem(at: closetDir)
        }

        let option = StylePresets.defaults(for: .dailyOutfit)[0]
        store.currentPickByCategory[.dailyOutfit] = option

        // Render a crisp test garment image to PNG data.
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 120, height: 120))
        let testImage = renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 120, height: 120))
            UIColor.systemBrown.setFill()
            ctx.fill(CGRect(x: 24, y: 20, width: 72, height: 80))
        }
        let pngData = testImage.pngData()!

        let imported = await store.importClosetPhoto(data: pngData, label: "Vintage Jacket")
        #expect(imported)
        #expect(store.closetPieces.count == 1)
        #expect(store.currentEditorialBoard?.pieces.contains(where: { $0.label == "Vintage Jacket" }) == true)

        if let piece = store.closetPieces.first {
            #expect(store.closetImage(for: piece.fileName) != nil)
            store.deleteClosetPiece(piece)
            #expect(store.closetPieces.isEmpty)
            #expect(store.currentEditorialBoard?.pieces.contains(where: { $0.label == "Vintage Jacket" }) == false)
        }
    }

    @Test func studioAssetsExistForAllTwentyGarmentSilhouettes() {
        #expect(GarmentSilhouette.allCases.count == 20)
        for silhouette in GarmentSilhouette.allCases {
            #expect(UIImage(named: silhouette.assetName) != nil)
        }
    }

    @Test func expandedPresetsAndRestyleProduceDistinctCombinations() {
        let (store, suiteName, closetDir) = makeIsolatedStore()
        defer {
            UserDefaults.standard.removePersistentDomain(forName: suiteName)
            try? FileManager.default.removeItem(at: closetDir)
        }

        for category in StyleCategory.allCases {
            #expect(StylePresets.defaults(for: category).count >= 12)
        }

        let motoOption = StyleOption(title: "City Moto")
        store.currentPickByCategory[.dailyOutfit] = motoOption
        let firstBoard = store.currentEditorialBoard
        store.restyleCurrentBoard()
        let secondBoard = store.currentEditorialBoard

        #expect(firstBoard != nil)
        #expect(secondBoard != nil)
        #expect(firstBoard != secondBoard)
        #expect(firstBoard?.pieces.contains(where: { $0.silhouette == .leatherJacket }) == true)

        store.shuffleActiveMix()
        #expect(store.activeOptions.count >= StyleStore.minimumActiveOptions)
    }

    @Test func accessoryCurationOmitsScarfAndGlassesWhereMinimal() {
        let minimalBoard = EditorialLookBoard.board(for: StyleOption(title: "Minimalist Black"), category: .dailyOutfit)
        #expect(minimalBoard.pieces.count == 4)
        #expect(!minimalBoard.pieces.contains(where: { $0.silhouette == .silkScarf || $0.silhouette == .sunglasses }))

        let eveningBoard = EditorialLookBoard.board(for: StyleOption(title: "Silk Slip Evening"), category: .dailyOutfit)
        #expect(eveningBoard.pieces.count == 4)
        #expect(!eveningBoard.pieces.contains(where: { $0.silhouette == .silkScarf || $0.silhouette == .sunglasses }))

        let cozyBoard = EditorialLookBoard.board(for: StyleOption(title: "Cozy Knit"), category: .dailyOutfit)
        #expect(cozyBoard.pieces.count == 4)
        #expect(!cozyBoard.pieces.contains(where: { $0.silhouette == .silkScarf || $0.silhouette == .sunglasses }))

        let motoBoard = EditorialLookBoard.board(for: StyleOption(title: "City Moto"), category: .dailyOutfit)
        #expect(motoBoard.pieces.contains(where: { $0.silhouette == .sunglasses }))
        #expect(!motoBoard.pieces.contains(where: { $0.silhouette == .silkScarf }))

        let trenchBoard = EditorialLookBoard.board(for: StyleOption(title: "Parisian Trench"), category: .dailyOutfit)
        #expect(trenchBoard.pieces.contains(where: { $0.silhouette == .silkScarf }))
        #expect(!trenchBoard.pieces.contains(where: { $0.silhouette == .sunglasses }))
    }

    @Test func skinToneRecommendationsPersistAndLoadCuratedDialMix() {
        let suiteName = "StyleSpinnerTests.SkinTone.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let closetDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("StyleSpinnerClosetTests.\(UUID().uuidString)", isDirectory: true)
        defer {
            defaults.removePersistentDomain(forName: suiteName)
            try? FileManager.default.removeItem(at: closetDir)
        }

        let store1 = StyleStore(userDefaults: defaults, closetDirectoryURL: closetDir)
        #expect(store1.selectedSkinTone == nil)

        store1.setSkinTone(.tanGolden)
        let store2 = StyleStore(userDefaults: defaults, closetDirectoryURL: closetDir)
        #expect(store2.selectedSkinTone == .tanGolden)

        for tone in SkinToneCategory.allCases {
            let recs = store2.recommendedOutfits(for: tone)
            #expect(recs.count >= 3)
            for rec in recs {
                #expect(rec.board.pieces.count >= 4)
                #expect(!rec.whyItWorks.isEmpty)
            }
        }

        let tanRecs = store2.recommendedOutfits(for: .tanGolden, occasion: .casual)
        #expect(!tanRecs.isEmpty)
        if let first = tanRecs.first {
            store2.applySkinToneRecommendation(first)
            #expect(store2.currentPick?.title == first.option.title)
        }

        store2.loadToneCuratedMixOnDial(for: .fairCool)
        #expect(store2.selectedCategory == .dailyOutfit)
        #expect(store2.activeOptions.count >= StyleStore.minimumActiveOptions)
        #expect(store2.activeOptions.contains(where: { $0.title == "Berry & Poplin Edit" }))
    }
}
