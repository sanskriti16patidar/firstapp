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
    let isSaved: Bool
    let isLoggedToday: Bool
    var isImportingPhoto: Bool = false
    var customImageProvider: ((String) -> UIImage?)? = nil
    var onRestyle: (() -> Void)? = nil
    var onImportPhotoData: ((Data) -> Void)? = nil
    var onRemoveCustomPiece: ((UUID) -> Void)? = nil
    let onToggleSave: () -> Void
    let onWearToday: () -> Void

    private var displayedTags: [String] {
        let tags = pick?.tags ?? ["Curated", "Effortless", "Ready"]
        return Array(tags.prefix(3))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Razor-thin Cosmos hairline divider separating the dial from the spread
            Rectangle()
                .fill(StyleTheme.border)
                .frame(height: 0.75)
                .padding(.bottom, 2)

            // Monospaced Cosmos eyebrow + status row
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    if isSpinning {
                        Circle()
                            .fill(StyleTheme.accentTerracotta)
                            .frame(width: 5.5, height: 5.5)
                    }

                    Text(isSpinning ? "CURATING ELEMENT" : "ELEMENT · \(category.rawValue.uppercased())")
                        .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(isSpinning ? StyleTheme.primaryText : StyleTheme.secondaryText)
                }

                Spacer()

                if isSpinning {
                    ProgressView()
                        .tint(StyleTheme.primaryText)
                        .scaleEffect(0.78)
                } else if pick != nil {
                    Button(action: onToggleSave) {
                        Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundStyle(isSaved ? StyleTheme.accentTerracotta : StyleTheme.primaryText)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(StyleTheme.cardBackground))
                            .overlay(
                                Circle().stroke(
                                    isSaved ? StyleTheme.accentTerracotta.opacity(0.45) : StyleTheme.border,
                                    lineWidth: 0.75
                                )
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isSaved ? "Remove from Clusters" : "Save to Clusters")
                }
            }

            // Tight-tracked Cosmos sans headline
            Group {
                if let pick {
                    Text(pick.title)
                        .font(.system(size: 29, weight: .medium))
                        .tracking(-0.8)
                        .foregroundStyle(StyleTheme.primaryText)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                } else {
                    Text(isSpinning ? "Assembling your silhouette..." : "Spin or flick the dial to curate today’s flat-lay")
                        .font(.system(size: 19, weight: .regular))
                        .tracking(-0.4)
                        .foregroundStyle(StyleTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(.spring(response: 0.42, dampingFraction: 0.85), value: pick?.id)

            // Monochrome Cosmos descriptor tags
            HStack(spacing: 8) {
                ForEach(displayedTags, id: \.self) { tag in
                    Text(tag)
                        .font(.system(size: 11.5, weight: .medium))
                        .tracking(-0.1)
                        .foregroundStyle(pick == nil ? StyleTheme.secondaryText : StyleTheme.primaryText.opacity(0.85))
                        .padding(.horizontal, 11)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(StyleTheme.tagBackground)
                        )
                        .overlay(
                            Capsule()
                                .stroke(StyleTheme.border, lineWidth: 0.75)
                        )
                }
                Spacer(minLength: 0)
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
                .padding(.top, 4)
                .transition(.opacity.combined(with: .scale(scale: 0.98)))

                Text("“\(board.stylistNote)”")
                    .font(.system(size: 13.5, weight: .light))
                    .tracking(-0.1)
                    .foregroundStyle(StyleTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)

                HStack(spacing: 10) {
                    Button(action: onWearToday) {
                        Label(
                            isLoggedToday ? "Logged for Today" : "Wear Today",
                            systemImage: isLoggedToday ? "checkmark.circle.fill" : "calendar.badge.plus"
                        )
                        .font(.system(size: 13.5, weight: .semibold))
                        .tracking(-0.15)
                        .foregroundStyle(isLoggedToday ? Color.white : StyleTheme.specimenInk)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12.5)
                        .background(
                            Capsule()
                                .fill(isLoggedToday ? StyleTheme.addButtonGreen : StyleTheme.primaryText)
                        )
                    }
                    .buttonStyle(.plain)

                    Button(action: onToggleSave) {
                        Label(
                            isSaved ? "Saved" : "Save Look",
                            systemImage: isSaved ? "bookmark.fill" : "bookmark"
                        )
                        .font(.system(size: 13.5, weight: .medium))
                        .tracking(-0.15)
                        .foregroundStyle(isSaved ? StyleTheme.accentTerracotta : StyleTheme.primaryText)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12.5)
                        .background(
                            Capsule()
                                .fill(StyleTheme.cardBackground)
                        )
                        .overlay(
                            Capsule()
                                .stroke(isSaved ? StyleTheme.accentTerracotta.opacity(0.45) : StyleTheme.border, lineWidth: 0.9)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 4)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: pick?.id)
        .animation(.easeInOut(duration: 0.25), value: isSpinning)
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
            onRestyle: {},
            onImportPhotoData: { _ in },
            onToggleSave: {},
            onWearToday: {}
        )
        .padding(20)
    }
    .background(StyleTheme.background)
    .preferredColorScheme(.dark)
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
    .preferredColorScheme(.dark)
}
