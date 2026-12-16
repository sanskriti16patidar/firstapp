//
//  TodaysPickCardView.swift
//  StyleSpinner
//
//  Indyx-inspired editorial lookbook card showcasing the spun style alongside
//  an interactive flat-lay outfit collage, stylist note, and Wear Today / Save actions.
//

import SwiftUI

struct TodaysPickCardView: View {
    let category: StyleCategory
    let pick: StyleOption?
    let isSpinning: Bool
    let isSaved: Bool
    let isLoggedToday: Bool
    let onToggleSave: () -> Void
    let onWearToday: () -> Void

    private var displayedTags: [String] {
        let tags = pick?.tags ?? ["Curated", "Effortless", "Ready"]
        return Array(tags.prefix(3))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Top bar: icon badge + "TODAY'S PICK" label + save icon
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(StyleTheme.tagBackground)
                        .frame(width: 36, height: 36)

                    Image(systemName: pick?.symbolName ?? category.symbolName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(StyleTheme.primaryText)
                        .symbolEffect(.bounce, value: pick?.id)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("TODAY'S PICK")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .tracking(1.6)
                        .foregroundStyle(StyleTheme.accentTerracotta)

                    Text(category.rawValue)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(StyleTheme.secondaryText)
                }

                Spacer()

                if isSpinning {
                    ProgressView()
                        .tint(StyleTheme.accentTerracotta)
                        .scaleEffect(0.85)
                } else if pick != nil {
                    Button(action: onToggleSave) {
                        Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(isSaved ? StyleTheme.accentTerracotta : StyleTheme.primaryText)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(StyleTheme.tagBackground))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isSaved ? "Remove from Lookbook" : "Save to Lookbook")
                }
            }

            // Winning style headline or empty prompt
            Group {
                if let pick {
                    Text(pick.title)
                        .font(.system(size: 26, weight: .semibold, design: .serif))
                        .foregroundStyle(StyleTheme.primaryText)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                } else {
                    Text(isSpinning ? "Curating your look..." : "Spin the wheel to curate your flat-lay")
                        .font(.system(size: 20, weight: .medium, design: .serif))
                        .foregroundStyle(StyleTheme.secondaryText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(.spring(response: 0.42, dampingFraction: 0.85), value: pick?.id)

            // Three pill-shaped editorial style tags
            HStack(spacing: 8) {
                ForEach(displayedTags, id: \.self) { tag in
                    Text(tag)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(pick == nil ? StyleTheme.secondaryText : StyleTheme.primaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(StyleTheme.tagBackground)
                        )
                }
                Spacer(minLength: 0)
            }

            // Indyx-inspired Interactive Flat-Lay Collage Board + Stylist Note
            if let pick, !isSpinning {
                let board = EditorialLookBoard.board(for: pick, category: category)

                FlatLayCollageCanvas(board: board, boardID: pick.id)
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))

                Text("“\(board.stylistNote)”")
                    .font(.system(size: 13.5, design: .serif))
                    .italic()
                    .foregroundStyle(StyleTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)

                HStack(spacing: 10) {
                    Button(action: onWearToday) {
                        Label(
                            isLoggedToday ? "Logged for Today" : "Wear Today",
                            systemImage: isLoggedToday ? "checkmark.circle.fill" : "calendar.badge.plus"
                        )
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(StyleTheme.cardBackground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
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
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(isSaved ? StyleTheme.accentTerracotta : StyleTheme.primaryText)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 11)
                        .background(
                            Capsule()
                                .fill(StyleTheme.tagBackground)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 2)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(StyleTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: pick?.id)
        .animation(.easeInOut(duration: 0.25), value: isSpinning)
    }
}

#Preview {
    ScrollView {
        TodaysPickCardView(
            category: .dailyOutfit,
            pick: StylePresets.defaults(for: .dailyOutfit).first,
            isSpinning: false,
            isSaved: false,
            isLoggedToday: false,
            onToggleSave: {},
            onWearToday: {}
        )
        .padding()
    }
    .background(StyleTheme.background)
}
