//
//  StyleStore.swift
//  StyleSpinner
//
//  Manages categories, Atelier Dial spin physics/math, haptics, modal option editing,
//  Indyx-inspired Lookbook boards, dynamic restyling variations, and wardrobe photo imports.
//

import Foundation
import Observation
import SwiftUI
import UIKit

@Observable
final class StyleStore {
    // MARK: - Published State

    var selectedCategory: StyleCategory = .dailyOutfit
    var optionsByCategory: [StyleCategory: [StyleOption]]
    var wheelRotation: Double = 0
    var isSpinning: Bool = false
    var currentPickByCategory: [StyleCategory: StyleOption] = [:]
    var boardVariationByCategory: [StyleCategory: Int] = [:]
    var guardrailMessage: String?

    // Modal Sheets & Indyx-Inspired Lookbook / Closet State
    var savedBoards: [SavedLookBoard] = []
    var loggedDays: [String: LoggedDayLook] = [:]
    var closetPieces: [ClosetPhotoPiece] = []
    var pinnedPiecesByLookKey: [String: [ClosetPhotoPiece]] = [:]
    var selectedSkinTone: SkinToneCategory? = nil
    var showLookbookSheet: Bool = false
    var showCustomizeSheet: Bool = false
    var showSkinToneSheet: Bool = false
    var isImportingPhoto: Bool = false

    // MARK: - Constants & Persistence

    static let minimumActiveOptions = 2
    static let spinDuration: TimeInterval = 3.5

    private let userDefaults: UserDefaults
    private let closetDirectoryURL: URL
    private let storageKey = "StyleSpinner.optionsByCategory.v2"
    private let legacyStorageKey = "StyleSpinner.optionsByCategory.v1"
    private let savedBoardsKey = "StyleSpinner.savedBoards.v1"
    private let loggedDaysKey = "StyleSpinner.loggedDays.v1"
    private let closetPiecesKey = "StyleSpinner.closetPieces.v1"
    private let pinnedPiecesKey = "StyleSpinner.pinnedPieces.v1"
    private let skinToneKey = "StyleSpinner.skinTone.v1"

    private var spinTask: Task<Void, Never>?
    private var guardrailTask: Task<Void, Never>?
    private var lastManualBucket: Int = 0
    private var imageCache: [String: UIImage] = [:]

    // MARK: - Init

    init(userDefaults: UserDefaults = .standard, closetDirectoryURL: URL? = nil) {
        self.userDefaults = userDefaults
        self.closetDirectoryURL = closetDirectoryURL ?? Self.defaultClosetDirectoryURL()
        self.optionsByCategory = Self.loadOptions(
            from: userDefaults,
            key: "StyleSpinner.optionsByCategory.v2",
            legacyKey: "StyleSpinner.optionsByCategory.v1"
        )
        self.savedBoards = Self.loadJSON(from: userDefaults, key: "StyleSpinner.savedBoards.v1", defaultValue: [])
        self.loggedDays = Self.loadJSON(from: userDefaults, key: "StyleSpinner.loggedDays.v1", defaultValue: [:])
        self.closetPieces = Self.loadJSON(from: userDefaults, key: "StyleSpinner.closetPieces.v1", defaultValue: [])
        self.pinnedPiecesByLookKey = Self.loadJSON(from: userDefaults, key: "StyleSpinner.pinnedPieces.v1", defaultValue: [:])
        if let rawTone = userDefaults.string(forKey: "StyleSpinner.skinTone.v1") {
            self.selectedSkinTone = SkinToneCategory(rawValue: rawTone)
        }
    }

    // MARK: - Derived Properties

    /// All options (enabled + disabled) for the currently selected category.
    var currentOptions: [StyleOption] {
        optionsByCategory[selectedCategory] ?? []
    }

    /// Only the enabled options currently shown on the Atelier Dial.
    var activeOptions: [StyleOption] {
        currentOptions.filter(\.isEnabled)
    }

    /// The winning style option for the active category, if one has been spun.
    var currentPick: StyleOption? {
        currentPickByCategory[selectedCategory]
    }

    /// Current styling variation index for the active category.
    var currentBoardVariation: Int {
        boardVariationByCategory[selectedCategory] ?? 0
    }

    /// Index in `activeOptions` currently aligned under the 12 o'clock needle once a spin lands.
    var highlightedSliceIndex: Int? {
        guard !isSpinning, let pick = currentPick else { return nil }
        return activeOptions.firstIndex(where: { $0.id == pick.id })
    }

    /// Live slice index currently aligned under the 12 o'clock needle (during drag, idle, or locked).
    var alignedSliceIndex: Int? {
        guard !activeOptions.isEmpty else { return nil }
        if let highlighted = highlightedSliceIndex {
            return highlighted
        }
        return Self.winningSliceIndex(forRotation: wheelRotation, sliceCount: activeOptions.count)
    }

    /// The spun pick if locked, or the live option currently under the 12 o'clock needle.
    var livePreviewPick: StyleOption? {
        if let pick = currentPick {
            return pick
        }
        guard let idx = alignedSliceIndex, activeOptions.indices.contains(idx) else { return nil }
        return activeOptions[idx]
    }

    /// The editorial flat-lay board for `livePreviewPick` (locked or live-aligned), enriched with pinned pieces.
    var livePreviewBoard: EditorialLookBoard? {
        guard let pick = livePreviewPick else { return nil }
        return boardWithPinnedPieces(
            for: pick,
            category: selectedCategory,
            variation: currentBoardVariation
        )
    }

    /// The editorial flat-lay board for the active pick, enriched with any pinned user closet pieces.
    var currentEditorialBoard: EditorialLookBoard? {
        guard let pick = currentPick else { return nil }
        return boardWithPinnedPieces(
            for: pick,
            category: selectedCategory,
            variation: currentBoardVariation
        )
    }

    var isCurrentPickSaved: Bool {
        guard let pick = livePreviewPick else { return false }
        return savedBoards.contains { $0.title == pick.title && $0.category == selectedCategory }
    }

    var isCurrentPickLoggedToday: Bool {
        guard let pick = livePreviewPick else { return false }
        return loggedDays[Self.dayKey(for: .now)]?.title == pick.title
    }

    func pinnedPieces(for option: StyleOption, category: StyleCategory) -> [ClosetPhotoPiece] {
        let key = Self.lookKey(category: category, optionTitle: option.title)
        return pinnedPiecesByLookKey[key] ?? []
    }

    func boardWithPinnedPieces(
        for option: StyleOption,
        category: StyleCategory,
        variation: Int = 0
    ) -> EditorialLookBoard {
        let base = EditorialLookBoard.board(for: option, category: category, variation: variation)
        let pinned = pinnedPieces(for: option, category: category)
        guard !pinned.isEmpty else { return base }

        let extraPieces = pinned.enumerated().map { idx, item in
            item.asFlatLayPiece(index: idx)
        }
        return EditorialLookBoard(
            stylistNote: base.stylistNote,
            swatches: base.swatches,
            pieces: base.pieces + extraPieces
        )
    }

    // MARK: - Category Switching & Restyling

    func selectCategory(_ category: StyleCategory) {
        guard category != selectedCategory else { return }
        cancelPendingSpin()
        selectedCategory = category
        guardrailMessage = nil
        triggerImpact(style: .light)
    }

    /// Cycles the active flat-lay board through alternate wardrobe pairings and layouts.
    func restyleCurrentBoard() {
        guard livePreviewPick != nil, !isSpinning else { return }
        boardVariationByCategory[selectedCategory] = currentBoardVariation + 1
        triggerImpact(style: .light)
    }

    /// Locks the currently aligned wheel option as the active pick when user acts on the live preview.
    func lockAlignedPickIfNeeded() {
        guard currentPick == nil, let preview = livePreviewPick else { return }
        currentPickByCategory[selectedCategory] = preview
    }

    /// Shuffles which subset of options are active on the dial (up to 10 slices) for fresh variety.
    func shuffleActiveMix() {
        guard !isSpinning else { return }
        var options = currentOptions
        let targetActiveCount = min(max(options.count - 2, Self.minimumActiveOptions), 10)
        guard options.count > Self.minimumActiveOptions else { return }

        let shuffledIndices = Array(options.indices).shuffled()
        let selectedSet = Set(shuffledIndices.prefix(targetActiveCount))

        for idx in options.indices {
            options[idx].isEnabled = selectedSet.contains(idx)
        }
        optionsByCategory[selectedCategory] = options
        persistOptions()
        triggerImpact(style: .medium)
    }

    // MARK: - Wheel Spin & Math

    /// Spins the dial smoothly over 3.5 seconds, fires decelerating tick haptics,
    /// and selects the exact slice aligned with the 12 o'clock pointer.
    func spinWheel() {
        spinWheel(direction: 1.0, power: 0.25)
    }

    /// Supports both tap-to-spin and directional finger-flick spins.
    func spinWheel(direction: Double, power: Double) {
        let slices = activeOptions
        guard !isSpinning, slices.count >= Self.minimumActiveOptions else { return }

        let clampedPower = min(max(power, 0.0), 1.0)
        let normalizedDirection: Double = direction < 0 ? -1.0 : 1.0
        let extraSpins = Int(round(clampedPower * 2.0))

        isSpinning = true
        guardrailMessage = nil
        triggerImpact(style: .medium)

        let sliceAngle = 360.0 / Double(slices.count)
        let targetAngle = Self.nextSpinTargetAngle(
            from: wheelRotation,
            sliceCount: slices.count,
            direction: normalizedDirection,
            extraFullSpins: extraSpins
        )
        let startRotation = wheelRotation

        withAnimation(.easeOut(duration: Self.spinDuration)) {
            wheelRotation = targetAngle
        }

        // Track slice-boundary crossings and trigger final result haptic at 3.5s.
        spinTask?.cancel()
        spinTask = Task { [weak self] in
            guard let self else { return }
            let startTime = Date()
            var lastTickBucket = Int(floor(startRotation / sliceAngle))

            while !Task.isCancelled {
                let elapsed = Date().timeIntervalSince(startTime)
                let progress = min(max(elapsed / Self.spinDuration, 0), 1)

                // Match SwiftUI's easeOut curve approximation so ticks slow down with the dial.
                let easedProgress = 1.0 - pow(1.0 - progress, 2.2)
                let estimatedRotation = startRotation + (targetAngle - startRotation) * easedProgress
                let currentBucket = Int(floor(estimatedRotation / sliceAngle))

                if currentBucket != lastTickBucket && progress < 0.96 {
                    lastTickBucket = currentBucket
                    self.triggerImpact(style: .light, intensity: max(0.35, 1.0 - progress * 0.6))
                }

                if progress >= 1.0 {
                    break
                }

                try? await Task.sleep(for: .milliseconds(32))
            }

            guard !Task.isCancelled else { return }

            let winningIndex = Self.winningSliceIndex(
                forRotation: targetAngle,
                sliceCount: slices.count
            )
            if slices.indices.contains(winningIndex) {
                self.currentPickByCategory[self.selectedCategory] = slices[winningIndex]
                self.boardVariationByCategory[self.selectedCategory] = (self.boardVariationByCategory[self.selectedCategory] ?? 0) + 1
            }
            self.isSpinning = false
            self.triggerImpact(style: .rigid, intensity: 0.9)
            self.triggerNotification(type: .success)
        }
    }

    func updateManualDragRotation(_ newRotation: Double) {
        guard !isSpinning, activeOptions.count >= Self.minimumActiveOptions else { return }
        wheelRotation = newRotation

        let sliceAngle = 360.0 / Double(activeOptions.count)
        let bucket = Int(floor(newRotation / sliceAngle))
        if bucket != lastManualBucket {
            lastManualBucket = bucket
            triggerImpact(style: .light, intensity: 0.45)
        }
    }

    /// Generates a multi-rotation target angle that always avoids landing right on a slice divider.
    static func nextSpinTargetAngle(
        from currentRotation: Double,
        sliceCount: Int,
        direction: Double = 1.0,
        extraFullSpins: Int = 0
    ) -> Double {
        let fullSpins = Double(Int.random(in: 5...7) + max(0, extraFullSpins)) * 360.0
        let sliceAngle = 360.0 / Double(max(sliceCount, 1))
        let safeMargin = min(sliceAngle * 0.14, 8.0)

        var randomOffset = Double.random(in: 0..<360.0)
        let positionInSlice = randomOffset.truncatingRemainder(dividingBy: sliceAngle)

        // Nudge away from slice borders so the needle clearly points inside a slice.
        if positionInSlice < safeMargin {
            randomOffset += safeMargin
        } else if positionInSlice > sliceAngle - safeMargin {
            randomOffset -= safeMargin
        }

        let delta = fullSpins + randomOffset
        return direction < 0 ? (currentRotation - delta) : (currentRotation + delta)
    }

    /// Calculates which slice index sits under the fixed 12 o'clock needle for a given wheel rotation.
    ///
    /// Slices are drawn clockwise starting from -90° (12 o'clock):
    /// Slice `i` spans `[-90° + i * sliceAngle, -90° + (i + 1) * sliceAngle]`.
    static func winningSliceIndex(forRotation rotation: Double, sliceCount: Int) -> Int {
        guard sliceCount > 0 else { return 0 }
        let sliceAngle = 360.0 / Double(sliceCount)
        let normalized = ((-rotation).truncatingRemainder(dividingBy: 360.0) + 360.0)
            .truncatingRemainder(dividingBy: 360.0)
        return Int(normalized / sliceAngle) % sliceCount
    }

    // MARK: - Real Wardrobe Cutout Imports (Vision)

    /// Lifts a user photo's subject into a transparent PNG and pins it onto the current look.
    @discardableResult
    func importClosetPhoto(data: Data, label: String = "My Piece") async -> Bool {
        isImportingPhoto = true
        defer { isImportingPhoto = false }

        guard let pngData = await GarmentCutoutService.liftGarmentSubject(from: data) else {
            return false
        }

        do {
            try FileManager.default.createDirectory(at: closetDirectoryURL, withIntermediateDirectories: true)
            let id = UUID()
            let fileName = "piece-\(id.uuidString).png"
            let fileURL = closetDirectoryURL.appendingPathComponent(fileName)
            try pngData.write(to: fileURL)

            if let image = UIImage(data: pngData) {
                imageCache[fileName] = image
            }

            let trimmedLabel = label.trimmingCharacters(in: .whitespacesAndNewlines)
            let piece = ClosetPhotoPiece(
                id: id,
                label: trimmedLabel.isEmpty ? "My Piece" : trimmedLabel,
                fileName: fileName
            )
            closetPieces.insert(piece, at: 0)
            persistJSON(closetPieces, key: closetPiecesKey)

            if livePreviewPick != nil {
                lockAlignedPickIfNeeded()
                pinClosetPieceToCurrentPick(piece)
            }
            triggerNotification(type: .success)
            return true
        } catch {
            return false
        }
    }

    func pinClosetPieceToCurrentPick(_ piece: ClosetPhotoPiece) {
        guard let pick = currentPick else { return }
        let key = Self.lookKey(category: selectedCategory, optionTitle: pick.title)
        var current = pinnedPiecesByLookKey[key] ?? []
        if !current.contains(where: { $0.id == piece.id }) {
            current.append(piece)
            pinnedPiecesByLookKey[key] = current
            persistJSON(pinnedPiecesByLookKey, key: pinnedPiecesKey)
            triggerImpact(style: .light)
        }
    }

    func removePinnedPieceFromCurrentPick(_ pieceID: UUID) {
        guard let pick = currentPick else { return }
        let key = Self.lookKey(category: selectedCategory, optionTitle: pick.title)
        var current = pinnedPiecesByLookKey[key] ?? []
        current.removeAll { $0.id == pieceID }
        pinnedPiecesByLookKey[key] = current.isEmpty ? nil : current
        persistJSON(pinnedPiecesByLookKey, key: pinnedPiecesKey)
        triggerImpact(style: .light)
    }

    func deleteClosetPiece(_ piece: ClosetPhotoPiece) {
        closetPieces.removeAll { $0.id == piece.id }
        persistJSON(closetPieces, key: closetPiecesKey)

        for key in Array(pinnedPiecesByLookKey.keys) {
            pinnedPiecesByLookKey[key]?.removeAll { $0.id == piece.id }
            if pinnedPiecesByLookKey[key]?.isEmpty == true {
                pinnedPiecesByLookKey.removeValue(forKey: key)
            }
        }
        persistJSON(pinnedPiecesByLookKey, key: pinnedPiecesKey)

        imageCache.removeValue(forKey: piece.fileName)
        let fileURL = closetDirectoryURL.appendingPathComponent(piece.fileName)
        try? FileManager.default.removeItem(at: fileURL)
        triggerImpact(style: .medium)
    }

    func closetImage(for fileName: String) -> UIImage? {
        if let cached = imageCache[fileName] {
            return cached
        }
        let fileURL = closetDirectoryURL.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: fileURL),
              let image = UIImage(data: data) else {
            return nil
        }
        imageCache[fileName] = image
        return image
    }

    static func lookKey(category: StyleCategory, optionTitle: String) -> String {
        "\(category.rawValue)|\(optionTitle)"
    }

    // MARK: - Lookbook Archive & Outfit Calendar

    func toggleSaveCurrentBoard() {
        lockAlignedPickIfNeeded()
        guard let pick = currentPick else { return }
        if let existingIndex = savedBoards.firstIndex(where: { $0.title == pick.title && $0.category == selectedCategory }) {
            savedBoards.remove(at: existingIndex)
            persistJSON(savedBoards, key: savedBoardsKey)
            triggerImpact(style: .light)
            return
        }

        let editorial = EditorialLookBoard.board(
            for: pick,
            category: selectedCategory,
            variation: currentBoardVariation
        )
        let newBoard = SavedLookBoard(
            title: pick.title,
            category: selectedCategory,
            tags: pick.tags,
            swatches: editorial.swatches,
            stylistNote: editorial.stylistNote
        )
        savedBoards.insert(newBoard, at: 0)
        persistJSON(savedBoards, key: savedBoardsKey)
        triggerNotification(type: .success)
    }

    func deleteSavedBoard(_ board: SavedLookBoard) {
        savedBoards.removeAll { $0.id == board.id }
        persistJSON(savedBoards, key: savedBoardsKey)
        triggerImpact(style: .medium)
    }

    func logCurrentPickForToday() {
        lockAlignedPickIfNeeded()
        guard let pick = currentPick else { return }
        let editorial = EditorialLookBoard.board(
            for: pick,
            category: selectedCategory,
            variation: currentBoardVariation
        )
        let key = Self.dayKey(for: .now)
        let entry = LoggedDayLook(
            dayKey: key,
            title: pick.title,
            primaryHex: editorial.swatches.first ?? "#E0533C"
        )
        loggedDays[key] = entry
        persistJSON(loggedDays, key: loggedDaysKey)
        triggerNotification(type: .success)
    }

    func loggedLook(for date: Date) -> LoggedDayLook? {
        loggedDays[Self.dayKey(for: date)]
    }

    static func dayKey(for date: Date) -> String {
        let components = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let y = components.year ?? 0
        let m = components.month ?? 0
        let d = components.day ?? 0
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    // MARK: - Option Management (Add, Toggle, Delete, Reset)

    /// Adds a new custom option to the active category.
    @discardableResult
    func addOption(title rawTitle: String) -> Bool {
        let trimmed = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        var options = currentOptions
        // Avoid exact case-insensitive duplicates in the same category.
        if options.contains(where: { $0.title.caseInsensitiveCompare(trimmed) == .orderedSame }) {
            showGuardrail("“\(trimmed)” is already in \(selectedCategory.rawValue).")
            triggerNotification(type: .warning)
            return false
        }

        let newOption = StyleOption(
            title: trimmed,
            isEnabled: true,
            tags: ["Curated", "Personal", "Ready"],
            symbolName: selectedCategory.symbolName
        )
        options.append(newOption)
        optionsByCategory[selectedCategory] = options
        persistOptions()
        triggerImpact(style: .light)
        return true
    }

    /// Enables or disables an option. Blocks disabling if fewer than 2 active options would remain.
    func toggleOption(_ option: StyleOption) {
        guard !isSpinning else { return }
        var options = currentOptions
        guard let index = options.firstIndex(where: { $0.id == option.id }) else { return }

        if options[index].isEnabled && activeOptions.count <= Self.minimumActiveOptions {
            showGuardrail("Keep at least 2 active options so the dial can spin.")
            triggerNotification(type: .warning)
            return
        }

        options[index].isEnabled.toggle()
        optionsByCategory[selectedCategory] = options
        persistOptions()
        triggerImpact(style: .light)
    }

    /// Deletes an option if at least 2 active options remain afterwards.
    func deleteOption(_ option: StyleOption) {
        guard !isSpinning else { return }
        var options = currentOptions
        guard let index = options.firstIndex(where: { $0.id == option.id }) else { return }

        let remainingActiveCount = options.enumerated().reduce(0) { partial, element in
            guard element.offset != index else { return partial }
            return partial + (element.element.isEnabled ? 1 : 0)
        }

        if remainingActiveCount < Self.minimumActiveOptions {
            showGuardrail("Keep at least 2 active options for the dial.")
            triggerNotification(type: .warning)
            return
        }

        options.remove(at: index)
        optionsByCategory[selectedCategory] = options
        if currentPickByCategory[selectedCategory]?.id == option.id {
            currentPickByCategory[selectedCategory] = nil
        }
        persistOptions()
        triggerImpact(style: .medium)
    }

    /// Convenience wrapper for SwiftUI `List.onDelete`.
    func deleteOptions(at offsets: IndexSet) {
        let itemsToDelete = offsets.compactMap { index in
            currentOptions.indices.contains(index) ? currentOptions[index] : nil
        }
        for item in itemsToDelete {
            deleteOption(item)
        }
    }

    /// Restores the built-in presets for all categories and clears stale results.
    func resetPresets() {
        cancelPendingSpin()
        optionsByCategory = StylePresets.allDefaults
        currentPickByCategory = [:]
        boardVariationByCategory = [:]
        guardrailMessage = nil
        persistOptions()
        triggerNotification(type: .success)
    }

    // MARK: - Manual Skin Tone Suggestions

    func setSkinTone(_ tone: SkinToneCategory?) {
        selectedSkinTone = tone
        if let tone {
            userDefaults.set(tone.rawValue, forKey: skinToneKey)
        } else {
            userDefaults.removeObject(forKey: skinToneKey)
        }
        triggerImpact(style: .light)
    }

    func recommendedOutfits(for tone: SkinToneCategory, occasion: StyleOccasion = .all) -> [SkinToneRecommendation] {
        let options = optionsByCategory[.dailyOutfit] ?? StylePresets.defaults(for: .dailyOutfit)
        return SkinToneAdvisor.recommendations(for: tone, occasion: occasion, availableOptions: options)
    }

    /// Selects a recommended outfit directly onto the Today's Pick spread and rotates the dial to match.
    func applySkinToneRecommendation(_ recommendation: SkinToneRecommendation) {
        cancelPendingSpin()
        selectedCategory = recommendation.category

        var options = optionsByCategory[recommendation.category] ?? StylePresets.defaults(for: recommendation.category)
        if let idx = options.firstIndex(where: { $0.title.caseInsensitiveCompare(recommendation.option.title) == .orderedSame }) {
            options[idx].isEnabled = true
            optionsByCategory[recommendation.category] = options
            currentPickByCategory[recommendation.category] = options[idx]
        } else {
            var added = recommendation.option
            added.isEnabled = true
            options.append(added)
            optionsByCategory[recommendation.category] = options
            currentPickByCategory[recommendation.category] = added
        }

        let enabled = options.filter(\.isEnabled)
        if let sliceIdx = enabled.firstIndex(where: { $0.title.caseInsensitiveCompare(recommendation.option.title) == .orderedSame }),
           !enabled.isEmpty {
            let sliceAngle = 360.0 / Double(enabled.count)
            wheelRotation = -(Double(sliceIdx) + 0.5) * sliceAngle
        }

        persistOptions()
        triggerImpact(style: .medium)
    }

    /// Loads only the best-matched outfits for the chosen skin tone onto the Daily Outfit dial.
    func loadToneCuratedMixOnDial(for tone: SkinToneCategory) {
        cancelPendingSpin()
        selectedCategory = .dailyOutfit
        var options = optionsByCategory[.dailyOutfit] ?? StylePresets.defaults(for: .dailyOutfit)
        let matchedTitles = SkinToneAdvisor.recommendedTitles(for: tone)

        for idx in options.indices {
            let titleKey = options[idx].title.lowercased()
            options[idx].isEnabled = matchedTitles.contains(titleKey)
        }

        // Ensure at least minimumActiveOptions remain active
        if options.filter(\.isEnabled).count < Self.minimumActiveOptions {
            for idx in options.indices where options.filter(\.isEnabled).count < Self.minimumActiveOptions {
                options[idx].isEnabled = true
            }
        }

        optionsByCategory[.dailyOutfit] = options
        currentPickByCategory[.dailyOutfit] = nil
        persistOptions()
        triggerNotification(type: .success)
    }

    // MARK: - Private Helpers

    private static func defaultClosetDirectoryURL() -> URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return appSupport.appendingPathComponent("StyleSpinnerCloset", isDirectory: true)
    }

    private func cancelPendingSpin() {
        spinTask?.cancel()
        spinTask = nil
        isSpinning = false
    }

    private func showGuardrail(_ message: String) {
        guardrailMessage = message
        guardrailTask?.cancel()
        guardrailTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) {
                self?.guardrailMessage = nil
            }
        }
    }

    private func persistOptions() {
        let rawMap = Dictionary(
            uniqueKeysWithValues: optionsByCategory.map { ($0.key.rawValue, $0.value) }
        )
        persistJSON(rawMap, key: storageKey)
    }

    private func persistJSON<T: Encodable>(_ value: T, key: String) {
        if let encoded = try? JSONEncoder().encode(value) {
            userDefaults.set(encoded, forKey: key)
        }
    }

    private static func loadJSON<T: Decodable>(
        from userDefaults: UserDefaults,
        key: String,
        defaultValue: T
    ) -> T {
        guard let data = userDefaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode(T.self, from: data)
        else {
            return defaultValue
        }
        return decoded
    }

    private static func loadOptions(
        from userDefaults: UserDefaults,
        key: String,
        legacyKey: String
    ) -> [StyleCategory: [StyleOption]] {
        if let data = userDefaults.data(forKey: key),
           let decoded = try? JSONDecoder().decode([String: [StyleOption]].self, from: data) {
            var result = StylePresets.allDefaults
            for category in StyleCategory.allCases {
                if let saved = decoded[category.rawValue],
                   saved.filter(\.isEnabled).count >= minimumActiveOptions {
                    var merged = saved
                    for preset in StylePresets.defaults(for: category) {
                        if !merged.contains(where: { $0.title.caseInsensitiveCompare(preset.title) == .orderedSame }) {
                            var disabledPreset = preset
                            disabledPreset.isEnabled = false
                            merged.append(disabledPreset)
                        }
                    }
                    result[category] = merged
                }
            }
            return result
        }

        // Preserve any custom options added in v1 when upgrading to the expanded v2 catalog.
        var upgraded = StylePresets.allDefaults
        if let legacyData = userDefaults.data(forKey: legacyKey),
           let legacyDecoded = try? JSONDecoder().decode([String: [StyleOption]].self, from: legacyData) {
            for category in StyleCategory.allCases {
                guard let legacyOptions = legacyDecoded[category.rawValue] else { continue }
                var merged = upgraded[category] ?? []
                for item in legacyOptions {
                    if !merged.contains(where: { $0.title.caseInsensitiveCompare(item.title) == .orderedSame }) {
                        merged.append(item)
                    }
                }
                upgraded[category] = merged
            }
        }
        return upgraded
    }

    private func triggerImpact(style: UIImpactFeedbackGenerator.FeedbackStyle, intensity: CGFloat = 1.0) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred(intensity: intensity)
    }

    private func triggerNotification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let notif = UINotificationFeedbackGenerator()
        notif.prepare()
        notif.notificationOccurred(type)
    }
}
