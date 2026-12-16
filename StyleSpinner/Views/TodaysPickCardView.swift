//
//  TodaysPickCardView.swift
//  StyleSpinner
//
//  Indyx-inspired minimalist editorial result card displaying the winning style.
//

import SwiftUI

struct TodaysPickCardView: View {
    let category: StyleCategory
    let pick: StyleOption?
    let isSpinning: Bool

    private var displayedTags: [String] {
        let tags = pick?.tags ?? ["Curated", "Effortless", "Ready"]
        return Array(tags.prefix(3))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Top bar: icon badge + "TODAY'S PICK" label + category badge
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
                    Text(isSpinning ? "Curating your look..." : "Spin the wheel to pick your look")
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
    }
}

#Preview {
    VStack(spacing: 16) {
        TodaysPickCardView(
            category: .vibe,
            pick: StylePresets.defaults(for: .vibe).first,
            isSpinning: false
        )
        TodaysPickCardView(
            category: .dailyOutfit,
            pick: nil,
            isSpinning: false
        )
    }
    .padding()
    .background(StyleTheme.background)
}
