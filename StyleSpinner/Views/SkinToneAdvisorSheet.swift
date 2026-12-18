//
//  SkinToneAdvisorSheet.swift
//  StyleSpinner
//
//  Manual skin-tone & undertone selector paired with curated flat-lay outfit
//  recommendations for when users feel unsure what to wear.
//

import SwiftUI

struct SkinToneAdvisorSheet: View {
    @Bindable var store: StyleStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedOccasion: StyleOccasion = .all

    var body: some View {
        NavigationStack {
            ZStack {
                StyleTheme.background
                    .ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        skinTonePickerCard

                        if let activeTone = store.selectedSkinTone {
                            occasionFilterBar
                            recommendationsSection(for: activeTone)
                            loadToDialButton(for: activeTone)
                        } else {
                            tonePromptCard
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle("Tone Match Stylist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if store.selectedSkinTone != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                store.setSkinTone(nil)
                            }
                        } label: {
                            Text("Clear")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(StyleTheme.secondaryText)
                                .fixedSize()
                        }
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13.5, weight: .bold))
                            .foregroundStyle(StyleTheme.specimenInk)
                    }
                    .accessibilityLabel("Done")
                }
            }
        }
        .preferredColorScheme(.light)
    }

    // MARK: - Skin Tone Picker

    private var skinTonePickerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("YOUR SKIN TONE")
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .tracking(1.3)
                    .foregroundStyle(StyleTheme.secondaryText)

                Text("Pick what matches you best")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .tracking(-0.4)
                    .foregroundStyle(StyleTheme.primaryText)
            }

            HStack(spacing: 8) {
                ForEach(SkinToneCategory.allCases) { tone in
                    let isSelected = store.selectedSkinTone == tone

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                            store.setSkinTone(tone)
                        }
                    } label: {
                        VStack(spacing: 7) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: tone.swatchHex))
                                    .frame(width: 44, height: 44)
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                isSelected ? StyleTheme.specimenInk : Color.black.opacity(0.12),
                                                lineWidth: isSelected ? 2.5 : 1.0
                                            )
                                    )

                                if isSelected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(tone == .deepRich || tone == .tanGolden ? Color.white : StyleTheme.specimenInk)
                                }
                            }

                            Text(tone.displayName.replacingOccurrences(of: " · ", with: "\n"))
                                .font(.system(size: 10.5, weight: isSelected ? .bold : .medium, design: .rounded))
                                .foregroundStyle(isSelected ? StyleTheme.primaryText : StyleTheme.secondaryText)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(isSelected ? StyleTheme.pastelYellow.opacity(0.32) : Color.clear)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tone.displayName)
                }
            }

            if let tone = store.selectedSkinTone {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Text(tone.undertoneSummary.uppercased())
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .tracking(0.9)
                            .foregroundStyle(StyleTheme.specimenInk.opacity(0.72))

                        Spacer()

                        HStack(spacing: 4) {
                            ForEach(tone.flatteringSwatches, id: \.self) { hex in
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 11, height: 11)
                                    .overlay(Circle().stroke(StyleTheme.border, lineWidth: 0.75))
                            }
                        }
                    }

                    Text("Best colors: \(tone.bestColorCue)")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(StyleTheme.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(StyleTheme.pastelYellow.opacity(0.45))
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(StyleTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 0.75)
        )
    }

    // MARK: - Mood / Occasion Filter

    private var occasionFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(StyleOccasion.allCases) { occasion in
                    let isSelected = selectedOccasion == occasion
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                            selectedOccasion = occasion
                        }
                    } label: {
                        Text(occasion.rawValue)
                            .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                            .foregroundStyle(isSelected ? Color.white : StyleTheme.secondaryText)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8.5)
                            .background(
                                Capsule()
                                    .fill(isSelected ? StyleTheme.specimenInk : StyleTheme.cardBackground)
                            )
                            .overlay(
                                Capsule()
                                    .stroke(isSelected ? Color.clear : StyleTheme.border, lineWidth: 0.75)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Recommendations

    private func recommendationsSection(for tone: SkinToneCategory) -> some View {
        let recs = store.recommendedOutfits(for: tone, occasion: selectedOccasion)

        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text("SUGGESTED OUTFITS FOR YOU")
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .tracking(1.3)
                    .foregroundStyle(StyleTheme.secondaryText)

                Text("Flattering picks when you’re unsure")
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                    .tracking(-0.4)
                    .foregroundStyle(StyleTheme.primaryText)
            }

            ForEach(recs) { rec in
                recommendationCard(rec)
            }
        }
    }

    private func recommendationCard(_ rec: SkinToneRecommendation) -> some View {
        let accent = StyleTheme.pastelAccent(for: rec.option.title)
        let isAlreadyLoggedToday = store.loggedLook(for: .now)?.title == rec.option.title

        return VStack(alignment: .leading, spacing: 0) {
            // Color-blocked pastel banner
            ZStack(alignment: .topTrailing) {
                accent

                Image(systemName: "plus")
                    .font(.system(size: 46, weight: .black))
                    .foregroundStyle(Color.white.opacity(0.22))
                    .rotationEffect(.degrees(14))
                    .offset(x: -10, y: 6)

                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.90))
                            .frame(width: 34, height: 34)

                        Image(systemName: rec.option.symbolName)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(StyleTheme.specimenInk)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(rec.occasion.rawValue.uppercased())
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .tracking(1.0)
                            .foregroundStyle(StyleTheme.specimenInk.opacity(0.68))

                        Text(rec.option.title)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .tracking(-0.4)
                            .foregroundStyle(StyleTheme.specimenInk)
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        ForEach(rec.board.swatches, id: \.self) { hex in
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(Color(hex: hex))
                                .frame(width: 12, height: 12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        .stroke(Color.white.opacity(0.75), lineWidth: 0.75)
                                )
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
            }
            .clipped()

            VStack(alignment: .leading, spacing: 12) {
                // Studio cutout garment row
                HStack(spacing: 6) {
                    ForEach(rec.board.pieces.prefix(4)) { piece in
                        VStack(spacing: 4) {
                            Image(piece.silhouette.assetName)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 50, height: 54)
                                .shadow(color: Color.black.opacity(0.14), radius: 4, x: 0, y: 2)

                            Text(piece.label)
                                .font(.system(size: 9.5, weight: .medium, design: .rounded))
                                .foregroundStyle(StyleTheme.secondaryText)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 8)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(StyleTheme.specimenMat)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(StyleTheme.border, lineWidth: 0.65)
                )

                Text(rec.whyItWorks)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(StyleTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 10) {
                    Button {
                        store.applySkinToneRecommendation(rec)
                        dismiss()
                    } label: {
                        Label("Select Outfit", systemImage: "sparkles")
                            .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(Capsule().fill(StyleTheme.specimenInk))
                    }
                    .buttonStyle(.plain)

                    Button {
                        store.applySkinToneRecommendation(rec)
                        store.logCurrentPickForToday()
                        dismiss()
                    } label: {
                        Label(
                            isAlreadyLoggedToday ? "Wearing Today" : "Wear Today",
                            systemImage: isAlreadyLoggedToday ? "checkmark.circle.fill" : "calendar.badge.plus"
                        )
                        .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(isAlreadyLoggedToday ? Color.white : StyleTheme.specimenInk)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 11)
                        .background(
                            Capsule().fill(isAlreadyLoggedToday ? StyleTheme.addButtonGreen : StyleTheme.subtleSurface)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(14)
        }
        .background(StyleTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 0.75)
        )
    }

    private func loadToDialButton(for tone: SkinToneCategory) -> some View {
        Button {
            store.loadToneCuratedMixOnDial(for: tone)
            dismiss()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "dial.medium.fill")
                    .font(.system(size: 14, weight: .semibold))
                Text("Spin Only \(tone.shortLabel) Matches")
                    .font(.system(size: 14.5, weight: .bold, design: .rounded))
            }
            .foregroundStyle(StyleTheme.specimenInk)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                Capsule()
                    .fill(StyleTheme.pastelPink)
            )
            .overlay(
                Capsule()
                    .stroke(StyleTheme.specimenInk.opacity(0.22), lineWidth: 1.0)
            )
        }
        .buttonStyle(.plain)
    }

    private var tonePromptCard: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(StyleTheme.pastelPink.opacity(0.55))
                    .frame(width: 52, height: 52)

                Image(systemName: "wand.and.stars")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(StyleTheme.specimenInk)
            }

            Text("Unsure what flatters you today?")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(StyleTheme.primaryText)

            Text("Tap your skin tone above to unlock tailored outfit flat-lays, best-color notes, and a custom tone-matched wheel.")
                .font(.system(size: 13.5))
                .foregroundStyle(StyleTheme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(StyleTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 0.75)
        )
    }
}

#Preview("Unselected Tone") {
    let suite = "StyleSpinner.Preview.ToneEmpty.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite) ?? .standard
    return SkinToneAdvisorSheet(store: StyleStore(userDefaults: defaults))
        .preferredColorScheme(.light)
}

#Preview("Tan Golden Selected") {
    let suite = "StyleSpinner.Preview.ToneSelected.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite) ?? .standard
    let store = StyleStore(userDefaults: defaults)
    store.setSkinTone(.tanGolden)
    return SkinToneAdvisorSheet(store: store)
        .preferredColorScheme(.light)
}
