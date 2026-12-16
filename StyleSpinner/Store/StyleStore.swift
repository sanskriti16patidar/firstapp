//
//  StyleStore.swift
//  StyleSpinner
//
//  Manages categories, wheel spin physics/math, haptics, custom option editing,
//  Indyx-inspired Lookbook boards, weekly outfit calendar logging, and UserDefaults persistence.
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
    var guardrailMessage: String?

    // Indyx-Inspired Lookbook & Outfit Calendar State
    var savedBoards: [SavedLookBoard] = []
    var loggedDays: [String: LoggedDayLook] = [:]
    var showLookbookSheet: Bool = false

    // MARK: - Constants & Persistence

    static let minimumActiveOptions = 2
    static let spinDuration: TimeInterval = 3.5

    private let userDefaults: UserDefaults
    private let storageKey = "StyleSpinner.optionsByCategory.v1"
    private let savedBoardsKey = "StyleSpinner.savedBoards.v1"
    private let loggedDaysKey = "StyleSpinner.loggedDays.v1"

    private var spinTask: Task<Void, Never>?
    private var guardrailTask: Task<Void, Never>?
    private var lastManualBucket: Int = 0

    // MARK: - Init

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.optionsByCategory = Self.loadOptions(from: userDefaults, key: "StyleSpinner.optionsByCategory.v1")
        self.savedBoards = Self.loadJSON(from: userDefaults, key: "StyleSpinner.savedBoards.v1", defaultValue: [])
        self.loggedDays = Self.loadJSON(from: userDefaults, key: "StyleSpinner.loggedDays.v1", defaultValue: [:])
    }

    // MARK: - Derived Properties

    /// All options (enabled + disabled) for the currently selected category.
    var currentOptions: [StyleOption] {
        optionsByCategory[selectedCategory] ?? []
    }

    /// Only the enabled options currently shown on the spinning wheel.
    var activeOptions: [StyleOption] {
        currentOptions.filter(\.isEnabled)
    }

    /// The winning style option for the active category, if one has been spun.
    var currentPick: StyleOption? {
        currentPickByCategory[selectedCategory]
    }

    /// The editorial flat-lay board for the active pick (or a curated preview board when idle).
    var currentEditorialBoard: EditorialLookBoard? {
        guard let pick = currentPick else { return nil }
        return EditorialLookBoard.board(for: pick, category: selectedCategory)
    }

    var isCurrentPickSaved: Bool {
        guard let pick = currentPick else { return false }
        return savedBoards.contains { $0.title == pick.title && $0.category == selectedCategory }
    }

    var isCurrentPickLoggedToday: Bool {
        guard let pick = currentPick else { return false }
        return loggedDays[Self.dayKey(for: .now)]?.title == pick.title
    }

    // MARK: - Category Switching

    func selectCategory(_ category: StyleCategory) {
        guard category != selectedCategory else { return }
        cancelPendingSpin()
        selectedCategory = category
        guardrailMessage = nil
        triggerImpact(style: .light)
    }

    // MARK: - Wheel Spin & Math

    /// Spins the wheel smoothly over 3.5 seconds, fires decelerating tick haptics,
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

                // Match SwiftUI's easeOut curve approximation so ticks slow down with the wheel.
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

    // MARK: - Lookbook Archive & Outfit Calendar

    func toggleSaveCurrentBoard() {
        guard let pick = currentPick else { return }
        if let existingIndex = savedBoards.firstIndex(where: { $0.title == pick.title && $0.category == selectedCategory }) {
            savedBoards.remove(at: existingIndex)
            persistJSON(savedBoards, key: savedBoardsKey)
            triggerImpact(style: .light)
            return
        }

        let editorial = EditorialLookBoard.board(for: pick, category: selectedCategory)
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
        guard let pick = currentPick else { return }
        let editorial = EditorialLookBoard.board(for: pick, category: selectedCategory)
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
            showGuardrail("Keep at least 2 active options so the wheel can spin.")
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
            showGuardrail("Keep at least 2 active options for the wheel.")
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
        guardrailMessage = nil
        persistOptions()
        triggerNotification(type: .success)
    }

    // MARK: - Private Helpers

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
        key: String
    ) -> [StyleCategory: [StyleOption]] {
        guard let data = userDefaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([String: [StyleOption]].self, from: data)
        else {
            return StylePresets.allDefaults
        }

        var result = StylePresets.allDefaults
        for category in StyleCategory.allCases {
            if let saved = decoded[category.rawValue],
               saved.filter(\.isEnabled).count >= minimumActiveOptions {
                result[category] = saved
            }
        }
        return result
    }

    private func triggerImpact(style: UIImpactFeedbackGenerator.FeedbackStyle, intensity: CGFloat = 1.0) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred(intensity: intensity)
    }

    private func triggerNotification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        let notif = UINotificationFeedbackGenerator()
        notif.prepare()
        notif.notificationOccurred(type)
    }
}
