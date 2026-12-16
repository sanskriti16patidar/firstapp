//
//  StyleStore.swift
//  StyleSpinner
//
//  Manages categories, wheel spin physics/math, directional flicks, power-charge spins,
//  mechanical haptics & synthesized sound, confetti bursts, lookbook vault, and UserDefaults persistence.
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

    // Crazy Studio & Feedback State
    var pointerKickAngle: Double = 0
    var confettiBurstID: UUID?
    var isSoundEnabled: Bool {
        didSet {
            userDefaults.set(isSoundEnabled, forKey: soundKey)
        }
    }
    var savedLooks: [SavedLook] = []
    var totalSpins: Int = 0
    var spinStreak: Int = 0
    var showTripleSpinStudio: Bool = false
    var showLookbookVault: Bool = false

    // MARK: - Constants & Persistence

    static let minimumActiveOptions = 2
    static let spinDuration: TimeInterval = 3.5

    private let userDefaults: UserDefaults
    private let storageKey = "StyleSpinner.optionsByCategory.v1"
    private let savedLooksKey = "StyleSpinner.savedLooks.v1"
    private let soundKey = "StyleSpinner.soundEnabled.v1"
    private let totalSpinsKey = "StyleSpinner.totalSpins.v1"
    private let streakKey = "StyleSpinner.spinStreak.v1"
    private let lastSpinDayKey = "StyleSpinner.lastSpinDay.v1"

    private var spinTask: Task<Void, Never>?
    private var guardrailTask: Task<Void, Never>?
    private var lastManualBucket: Int = 0

    // MARK: - Init

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.optionsByCategory = Self.loadOptions(from: userDefaults, key: "StyleSpinner.optionsByCategory.v1")
        self.savedLooks = Self.loadSavedLooks(from: userDefaults, key: "StyleSpinner.savedLooks.v1")
        self.isSoundEnabled = userDefaults.object(forKey: "StyleSpinner.soundEnabled.v1") as? Bool ?? true
        self.totalSpins = userDefaults.integer(forKey: "StyleSpinner.totalSpins.v1")
        self.spinStreak = userDefaults.integer(forKey: "StyleSpinner.spinStreak.v1")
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

    /// Checks whether all 3 categories currently have a spun pick ready for a full lookbook card.
    var currentTripleCombo: SavedLook? {
        guard let outfit = currentPickByCategory[.dailyOutfit],
              let vibe = currentPickByCategory[.vibe],
              let palette = currentPickByCategory[.colorPalette]
        else {
            return nil
        }

        let mergedTags = Array((outfit.tags.prefix(1) + vibe.tags.prefix(1) + palette.tags.prefix(1)))
        let score = Self.compatibilityScore(outfit: outfit.title, vibe: vibe.title, palette: palette.title)
        return SavedLook(
            outfit: outfit.title,
            vibe: vibe.title,
            palette: palette.title,
            tags: mergedTags.isEmpty ? ["Curated", "Editorial", "Ready"] : mergedTags,
            matchScore: score
        )
    }

    // MARK: - Category Switching

    func selectCategory(_ category: StyleCategory) {
        guard category != selectedCategory else { return }
        cancelPendingSpin()
        selectedCategory = category
        guardrailMessage = nil
        triggerImpact(style: .light)
    }

    // MARK: - Wheel Spin, Flick & Power Charge

    /// Standard spin entrypoint (tapping center hub, wheel, or shaking phone).
    func spinWheel() {
        spinWheel(direction: 1.0, power: 0.35)
    }

    /// Spins the wheel smoothly with optional direction (+1 clockwise / -1 counter-clockwise)
    /// and charge power (`0.0` normal to `1.0` hyper-spin), triggering peg ticks, needle kicks,
    /// synthesized clicks, confetti, and streak updates.
    func spinWheel(direction: Double, power: Double) {
        let slices = activeOptions
        guard !isSpinning, slices.count >= Self.minimumActiveOptions else { return }

        let clampedPower = min(max(power, 0.0), 1.0)
        let normalizedDirection: Double = direction < 0 ? -1.0 : 1.0
        let duration = Self.spinDuration + clampedPower * 1.1
        let extraFullSpins = Int(round(clampedPower * 5.0))

        isSpinning = true
        guardrailMessage = nil
        triggerImpact(style: clampedPower > 0.65 ? .heavy : .medium)

        let sliceAngle = 360.0 / Double(slices.count)
        let targetAngle = Self.nextSpinTargetAngle(
            from: wheelRotation,
            sliceCount: slices.count,
            direction: normalizedDirection,
            extraFullSpins: extraFullSpins
        )
        let startRotation = wheelRotation

        withAnimation(.easeOut(duration: duration)) {
            wheelRotation = targetAngle
        }

        spinTask?.cancel()
        spinTask = Task { [weak self] in
            guard let self else { return }
            let startTime = Date()
            var lastTickBucket = Int(floor(startRotation / sliceAngle))

            while !Task.isCancelled {
                let elapsed = Date().timeIntervalSince(startTime)
                let progress = min(max(elapsed / duration, 0), 1)

                // Match SwiftUI's easeOut curve approximation so ticks slow down with the wheel.
                let easedProgress = 1.0 - pow(1.0 - progress, 2.25)
                let estimatedRotation = startRotation + (targetAngle - startRotation) * easedProgress
                let currentBucket = Int(floor(estimatedRotation / sliceAngle))

                if currentBucket != lastTickBucket && progress < 0.97 {
                    lastTickBucket = currentBucket
                    let intensity = max(0.32, 1.0 - progress * 0.62)
                    self.triggerPegFeedback(direction: normalizedDirection, intensity: intensity)
                }

                if progress >= 1.0 {
                    break
                }

                try? await Task.sleep(for: .milliseconds(28))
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
            self.recordSpinCompletion()
            self.confettiBurstID = UUID()
            self.triggerImpact(style: .rigid, intensity: 0.95)
            self.triggerNotification(type: .success)
            if self.isSoundEnabled {
                SoundEngine.shared.playWinChime()
            }
        }
    }

    /// Updates rotation interactively during a finger-drag flick and emits tactile peg clicks.
    func updateManualDragRotation(_ newRotation: Double, delta: Double) {
        guard !isSpinning, activeOptions.count >= Self.minimumActiveOptions else { return }
        wheelRotation = newRotation

        let sliceAngle = 360.0 / Double(activeOptions.count)
        let bucket = Int(floor(newRotation / sliceAngle))
        if bucket != lastManualBucket {
            lastManualBucket = bucket
            triggerPegFeedback(direction: delta >= 0 ? 1.0 : -1.0, intensity: 0.55)
        }
    }

    /// Generates a multi-rotation target angle that always avoids landing right on a slice divider.
    static func nextSpinTargetAngle(
        from currentRotation: Double,
        sliceCount: Int,
        direction: Double = 1.0,
        extraFullSpins: Int = 0
    ) -> Double {
        let baseSpins = Int.random(in: 5...7) + max(0, extraFullSpins)
        let fullSpins = Double(baseSpins) * 360.0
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

    // MARK: - Lookbook Vault & Triple Spin Support

    func activeOptions(for category: StyleCategory) -> [StyleOption] {
        (optionsByCategory[category] ?? []).filter(\.isEnabled)
    }

    func applyTripleResult(outfit: StyleOption, vibe: StyleOption, palette: StyleOption) {
        currentPickByCategory[.dailyOutfit] = outfit
        currentPickByCategory[.vibe] = vibe
        currentPickByCategory[.colorPalette] = palette
        recordSpinCompletion()
        confettiBurstID = UUID()
        if isSoundEnabled {
            SoundEngine.shared.playWinChime()
        }
        triggerNotification(type: .success)
    }

    func saveLook(_ look: SavedLook) {
        let alreadyExists = savedLooks.contains {
            $0.outfit == look.outfit && $0.vibe == look.vibe && $0.palette == look.palette
        }
        guard !alreadyExists else {
            triggerImpact(style: .light)
            return
        }

        savedLooks.insert(look, at: 0)
        persistSavedLooks()
        triggerNotification(type: .success)
    }

    func isLookSaved(_ look: SavedLook) -> Bool {
        savedLooks.contains {
            $0.outfit == look.outfit && $0.vibe == look.vibe && $0.palette == look.palette
        }
    }

    func deleteSavedLook(_ look: SavedLook) {
        savedLooks.removeAll { $0.id == look.id }
        persistSavedLooks()
        triggerImpact(style: .medium)
    }

    /// Deterministic style synergy score between 88% and 99% for any 3-part lookbook recipe.
    static func compatibilityScore(outfit: String, vibe: String, palette: String) -> Int {
        let combined = "\(outfit)|\(vibe)|\(palette)"
        let hash = combined.unicodeScalars.reduce(0) { ($0 &* 31) &+ Int($1.value) }
        return 88 + abs(hash) % 12
    }

    /// Playful wardrobe persona label derived from total spins and saved looks.
    var stylePersona: String {
        if totalSpins >= 25 || savedLooks.count >= 6 {
            return "Editorial Director"
        } else if totalSpins >= 10 || savedLooks.count >= 3 {
            return "Lookbook Curator"
        } else if totalSpins >= 3 {
            return "Runway Explorer"
        } else {
            return "Fresh Muse"
        }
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

    private func triggerPegFeedback(direction: Double, intensity: Double) {
        triggerImpact(style: .light, intensity: intensity)
        if isSoundEnabled {
            SoundEngine.shared.playTick(intensity: intensity)
        }

        let kick = direction >= 0 ? -18.0 : 18.0
        withAnimation(.interactiveSpring(response: 0.08, dampingFraction: 0.55)) {
            pointerKickAngle = kick
        }
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(55))
            withAnimation(.spring(response: 0.18, dampingFraction: 0.6)) {
                self?.pointerKickAngle = 0
            }
        }
    }

    private func recordSpinCompletion() {
        totalSpins += 1
        userDefaults.set(totalSpins, forKey: totalSpinsKey)

        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: .now)
        if let lastDay = userDefaults.object(forKey: lastSpinDayKey) as? Date {
            let lastStart = calendar.startOfDay(for: lastDay)
            let dayDelta = calendar.dateComponents([.day], from: lastStart, to: todayStart).day ?? 0
            if dayDelta == 1 {
                spinStreak += 1
            } else if dayDelta > 1 || spinStreak == 0 {
                spinStreak = 1
            }
        } else {
            spinStreak = 1
        }
        userDefaults.set(todayStart, forKey: lastSpinDayKey)
        userDefaults.set(spinStreak, forKey: streakKey)
    }

    private func cancelPendingSpin() {
        spinTask?.cancel()
        spinTask = nil
        isSpinning = false
        pointerKickAngle = 0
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
        if let encoded = try? JSONEncoder().encode(rawMap) {
            userDefaults.set(encoded, forKey: storageKey)
        }
    }

    private func persistSavedLooks() {
        if let encoded = try? JSONEncoder().encode(savedLooks) {
            userDefaults.set(encoded, forKey: savedLooksKey)
        }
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

    private static func loadSavedLooks(
        from userDefaults: UserDefaults,
        key: String
    ) -> [SavedLook] {
        guard let data = userDefaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([SavedLook].self, from: data)
        else {
            return []
        }
        return decoded
    }

    func triggerImpact(style: UIImpactFeedbackGenerator.FeedbackStyle, intensity: CGFloat = 1.0) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred(intensity: intensity)
    }

    func triggerNotification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }
}
