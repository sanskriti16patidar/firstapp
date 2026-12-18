//
//  TodaysPickCardView.swift
//  StyleSpinner
//
//  Editorial magazine-style Today's Pick spread showcasing the spun style alongside
//  real flat-lay studio photography cutouts, Restyle variations, Vision imports, and Save/Wear actions.
//

import SwiftUI
import UIKit

struct TodaysPickCardView: View {
    let category: StyleCategory
    let pick: StyleOption?
    let board: EditorialLookBoard?
    let isSpinning: Bool
    var isLockedPick: Bool = true
    let isSaved: Bool
    let isLoggedToday: Bool
    var skinTone: SkinToneCategory? = nil
    var isImportingPhoto: Bool = false
    var customImageProvider: ((String) -> UIImage?)? = nil
    var onTapSkinTone: (() -> Void)? = nil
    var onRestyle: (() -> Void)? = nil
    var onImportPhotoData: ((Data) -> Void)? = nil
    var onRemoveCustomPiece: ((UUID) -> Void)? = nil
    let onToggleSave: () -> Void
    let onWearToday: () -> Void

    private var displayedTags: [String] {
        let tags = pick?.tags ?? ["Curated", "Effortless", "Ready"]
        return Array(tags.prefix(3))
    }

    private var leadSwatchColor: Color {
        if let hex = board?.swatches.first {
            return Color(hex: hex)
        }
        return StyleTheme.accentTerracotta
    }

    private var headerPastelColor: Color {
        if let pick {
            return StyleTheme.pastelAccent(for: pick.title)
        }
        return StyleTheme.pastelYellow
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Color-blocked pastel header banner with subtle geometric accents
            pastelHeaderBanner

            // Crisp white lower content body
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    HStack(spacing: 6) {
                        ForEach(displayedTags, id: \.self) { tag in
                            Text(tag)
                                .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                                .tracking(-0.1)
                                .foregroundStyle(pick == nil ? StyleTheme.secondaryText : StyleTheme.primaryText)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 5)
                                .background(
                                    Capsule()
                                        .fill(StyleTheme.tagBackground)
                                )
                        }
                    }

                    Spacer(minLength: 4)

                    if let board, !isSpinning {
                        HStack(spacing: 4) {
                            ForEach(board.swatches, id: \.self) { hex in
                                RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                                    .fill(Color(hex: hex))
                                    .frame(width: 14, height: 14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                                            .stroke(StyleTheme.border, lineWidth: 0.75)
                                    )
                            }
                        }
                    }
                }

                // Interactive Studio Flat-Lay Collage + Editorial Note + Actions
                if let pick, let board, !isSpinning {
                    FlatLayCollageCanvas(
                        board: board,
                        boardID: pick.id,
                        isImportingPhoto: isImportingPhoto,
                        customImageProvider: customImageProvider,
                        onRestyle: onRestyle,
                        onImportPhotoData: onImportPhotoData,
                        onRemoveCustomPiece: onRemoveCustomPiece
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))

                    Text("“\(board.stylistNote)”")
                        .font(.system(size: 13.5, weight: .regular))
                        .tracking(-0.1)
                        .foregroundStyle(StyleTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)

                    if let skinTone {
                        let toneAdvice = SkinToneAdvisor.matchNote(for: pick.title, tone: skinTone)
                        Button {
                            onTapSkinTone?()
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Circle()
                                    .fill(Color(hex: skinTone.swatchHex))
                                    .frame(width: 22, height: 22)
                                    .overlay(
                                        Circle()
                                            .stroke(StyleTheme.specimenInk.opacity(0.25), lineWidth: 1.0)
                                    )
                                    .padding(.top, 1)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(toneAdvice.badge)
                                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                        .tracking(0.9)
                                        .foregroundStyle(StyleTheme.specimenInk)

                                    Text(toneAdvice.tip)
                                        .font(.system(size: 12.5, weight: .medium, design: .rounded))
                                        .foregroundStyle(StyleTheme.primaryText)
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                }

                                Spacer(minLength: 4)

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(StyleTheme.secondaryText)
                                    .padding(.top, 4)
                            }
                            .padding(11)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(toneAdvice.isStrongMatch ? StyleTheme.pastelMint.opacity(0.36) : StyleTheme.pastelYellow.opacity(0.38))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(StyleTheme.border, lineWidth: 0.65)
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    HStack(spacing: 10) {
                        Button(action: onWearToday) {
                            Label(
                                isLoggedToday ? "Logged for Today" : "Wear Today",
                                systemImage: isLoggedToday ? "checkmark.circle.fill" : "calendar.badge.plus"
                            )
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .tracking(-0.15)
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(
                                Capsule()
                                    .fill(isLoggedToday ? StyleTheme.addButtonGreen : StyleTheme.specimenInk)
                            )
                        }
                        .buttonStyle(.plain)

                        Button(action: onToggleSave) {
                            Label(
                                isSaved ? "Saved" : "Save Look",
                                systemImage: isSaved ? "bookmark.fill" : "bookmark"
                            )
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .tracking(-0.15)
                            .foregroundStyle(StyleTheme.specimenInk)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 13)
                            .background(
                                Capsule()
                                    .fill(isSaved ? StyleTheme.pastelPink.opacity(0.62) : StyleTheme.subtleSurface)
                            )
                            .overlay(
                                Capsule()
                                    .stroke(isSaved ? StyleTheme.specimenInk.opacity(0.22) : StyleTheme.border, lineWidth: 0.75)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 2)
                }
            }
            .padding(16)
        }
        .background(StyleTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 0.85)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 5)
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: pick?.id)
        .animation(.easeInOut(duration: 0.25), value: isSpinning)
    }

    private var pastelHeaderBanner: some View {
        ZStack(alignment: .topTrailing) {
            headerPastelColor

            // Moodboard-style translucent white geometric pattern accents
            ZStack {
                Image(systemName: "plus")
                    .font(.system(size: 56, weight: .black))
                    .foregroundStyle(Color.white.opacity(0.22))
                    .rotationEffect(.degrees(14))
                    .offset(x: -14, y: 8)

                Circle()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: 44, height: 44)
                    .offset(x: -64, y: 36)

                Circle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 24, height: 24)
                    .offset(x: 12, y: -12)
            }
            .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.90))
                            .frame(width: 38, height: 38)

                        Image(systemName: pick?.symbolName ?? category.symbolName)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(StyleTheme.specimenInk)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(
                            isSpinning
                                ? "CURATING ELEMENT"
                                : (isLockedPick
                                    ? "TODAY'S PICK · \(category.rawValue.uppercased())"
                                    : "ON DIAL · \(category.rawValue.uppercased())")
                        )
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(1.1)
                        .foregroundStyle(StyleTheme.specimenInk.opacity(0.68))

                        if let pick {
                            Text(pick.title)
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .tracking(-0.5)
                                .foregroundStyle(StyleTheme.specimenInk)
                                .lineLimit(2)
                                .minimumScaleFactor(0.84)
                        } else {
                            Text(isSpinning ? "Assembling your look..." : "Spin the dial to curate")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .tracking(-0.4)
                                .foregroundStyle(StyleTheme.specimenInk)
                        }
                    }

                    Spacer(minLength: 4)

                    if isSpinning {
                        ProgressView()
                            .tint(StyleTheme.specimenInk)
                            .scaleEffect(0.82)
                    } else if pick != nil {
                        Button(action: onToggleSave) {
                            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(StyleTheme.specimenInk)
                                .frame(width: 34, height: 34)
                                .background(Circle().fill(Color.white.opacity(0.90)))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isSaved ? "Remove from Clusters" : "Save to Clusters")
                    }
                }

                if let pick, !isSpinning, !isLockedPick {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(StyleTheme.specimenInk)
                            .frame(width: 5.5, height: 5.5)
                        Text("LIVE PREVIEW · \(pick.tags.first?.uppercased() ?? "CURATED")")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .tracking(0.8)
                            .foregroundStyle(StyleTheme.specimenInk)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4.5)
                    .background(Capsule().fill(Color.white.opacity(0.86)))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
        }
        .clipped()
    }
}

#Preview("Parisian Trench (With Scarf)") {
    let sample = StylePresets.defaults(for: .dailyOutfit)[1]
    ScrollView {
        TodaysPickCardView(
            category: .dailyOutfit,
            pick: sample,
            board: EditorialLookBoard.board(for: sample, category: .dailyOutfit),
            isSpinning: false,
            isSaved: false,
            isLoggedToday: false,
            skinTone: .lightWarm,
            onRestyle: {},
            onImportPhotoData: { _ in },
            onToggleSave: {},
            onWearToday: {}
        )
        .padding(20)
    }
    .background(StyleTheme.background)
    .preferredColorScheme(.light)
}

#Preview("Silk Slip Evening (Clean 4-Piece)") {
    let sample = StylePresets.defaults(for: .dailyOutfit)[4]
    ScrollView {
        TodaysPickCardView(
            category: .dailyOutfit,
            pick: sample,
            board: EditorialLookBoard.board(for: sample, category: .dailyOutfit),
            isSpinning: false,
            isSaved: true,
            isLoggedToday: false,
            onRestyle: {},
            onImportPhotoData: { _ in },
            onToggleSave: {},
            onWearToday: {}
        )
        .padding(20)
    }
    .background(StyleTheme.background)
    .preferredColorScheme(.light)
}
