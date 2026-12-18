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

    @Test func modelLookPreviewAssetsExistForAllEditorialFormulas() {
        for assetName in EditorialLookBoard.allModelLookAssetNames {
            #expect(UIImage(named: assetName) != nil)
        }

        for category in StyleCategory.allCases {
            for option in StylePresets.defaults(for: category) {
                let board = EditorialLookBoard.board(for: option, category: category)
                #expect(!board.modelLookAssetName.isEmpty)
                #expect(UIImage(named: board.modelLookAssetName) != nil)
            }
        }
    }

    @Test func flatLayAndOnModelStaySynchronizedAcrossAllPresetsAndRestyle() {
        for category in StyleCategory.allCases {
            for option in StylePresets.defaults(for: category) {
                for variation in 0...2 {
                    let board = EditorialLookBoard.board(for: option, category: category, variation: variation)
                    let flatLaySilhouettes = Set(board.pieces.map(\.silhouette))
                    let validStudioSets = EditorialLookBoard.studioOutfitSilhouettes(forModelAssetName: board.modelLookAssetName)

                    #expect(
                        validStudioSets.contains(flatLaySilhouettes),
                        "Mismatch for \(option.title) (v=\(variation)) on \(board.modelLookAssetName): \(flatLaySilhouettes)"
                    )
                }
            }
        }

        // Verify Espresso Atelier aligns to the espresso silk slip studio lookbook
        let espressoBoard = EditorialLookBoard.board(for: StyleOption(title: "Espresso Atelier"), category: .vibe)
        #expect(espressoBoard.modelLookAssetName == "model_silk_slip")
        #expect(Set(espressoBoard.pieces.map(\.silhouette)) == [.blazer, .slipDress, .balletFlats, .crossbodyBag])

        // Verify Restyle advances both Flat-Lay garments and On-Model photo together
        let trenchOption = StyleOption(title: "Parisian Trench")
        let initial = EditorialLookBoard.board(for: trenchOption, category: .dailyOutfit, variation: 0)
        let restyled = EditorialLookBoard.board(for: trenchOption, category: .dailyOutfit, variation: 1)
        #expect(initial.modelLookAssetName == "model_parisian_trench")
        #expect(restyled.modelLookAssetName != initial.modelLookAssetName)
        #expect(Set(initial.pieces.map(\.silhouette)) != Set(restyled.pieces.map(\.silhouette)))
    }

    @Test func personalPieceAppearsOnModelAndPersistsPlacement() async throws {
        let suiteName = "StyleSpinnerTests.ModelPlacement.\(UUID().uuidString)"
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

        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 140, height: 220))
        let dressImage = renderer.image { ctx in
            UIColor.systemTeal.setFill()
            ctx.fill(CGRect(x: 20, y: 10, width: 100, height: 200))
        }
        let imported = await store1.importClosetPhoto(data: dressImage.pngData()!, label: "My Teal Dress")
        #expect(imported)

        let piece = try #require(store1.closetPieces.first)
        let pieceID = "closet-\(piece.id.uuidString)"

        // Verify personal piece is included in board passed to both Flat-Lay & On-Model views
        let board = try #require(store1.currentEditorialBoard)
        let customPieces = board.pieces.filter { $0.customImageFileName != nil }
        #expect(customPieces.count == 1)
        #expect(customPieces.first?.id == pieceID)

        // Update placement & zone and verify persistence in a new StyleStore instance
        let customPlacement = ModelOverlayPlacement(xRatio: 0.44, yRatio: 0.56, scale: 1.25, zone: .full)
        store1.updateModelPlacement(customPlacement, for: pieceID)

        let store2 = StyleStore(userDefaults: defaults, closetDirectoryURL: closetDir)
        let loaded = store2.modelPlacement(for: pieceID, customImage: store2.closetImage(for: piece.fileName))
        #expect(loaded == customPlacement)

        store2.applyModelFitZone(.side, for: pieceID)
        #expect(store2.modelPlacementByPieceID[pieceID]?.zone == .side)

        store2.deleteClosetPiece(piece)
        #expect(store2.modelPlacementByPieceID[pieceID] == nil)
    }
}
