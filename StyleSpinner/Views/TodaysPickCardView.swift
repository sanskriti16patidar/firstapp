//
//  TodaysPickCardView.swift
//  StyleSpinner
//
//  Indyx-inspired minimalist editorial result card with a 3D flip gesture
//  revealing a curated Stylist's Recipe for the winning look.
//

import SwiftUI

struct TodaysPickCardView: View {
    let category: StyleCategory
    let pick: StyleOption?
    let isSpinning: Bool
    let tripleCombo: SavedLook?
    let isComboSaved: Bool
    let onSaveCombo: (SavedLook) -> Void
    let onOpenTripleSpin: () -> Void

    @State private var isFlipped: Bool = false

    private var displayedTags: [String] {
        let tags = pick?.tags ?? ["Curated", "Effortless", "Ready"]
        return Array(tags.prefix(3))
    }

    var body: some View {
        ZStack {
            frontCard
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.6)

            if let pick {
                backCard(for: pick)
                    .opacity(isFlipped ? 1 : 0)
                    .rotation3DEffect(.degrees(isFlipped ? 0 : -180), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
            }
        }
        .onTapGesture {
            guard pick != nil, !isSpinning else { return }
            withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) {
                isFlipped.toggle()
            }
        }
        .onChange(of: pick?.id) { _, _ in
            if isFlipped {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                    isFlipped = false
                }
            }
        }
        .onChange(of: category) { _, _ in
            if isFlipped {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                    isFlipped = false
                }
            }
        }
    }

    // MARK: - Front Editorial Card

    private var frontCard: some View {
        VStack(alignment: .leading, spacing: 14) {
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
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.trianglehead.2.clockwise.rotate.90")
                            .font(.system(size: 10, weight: .bold))
                        Text("Styling Tip")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(StyleTheme.tagBackground)
                    )
                }
            }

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

                if let combo = tripleCombo {
                    Button {
                        onSaveCombo(combo)
                    } label: {
                        Image(systemName: isComboSaved ? "heart.fill" : "heart")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(isComboSaved ? StyleTheme.accentTerracotta : StyleTheme.primaryText)
                            .padding(8)
                            .background(Circle().fill(StyleTheme.tagBackground))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Save full look")
                }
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

    // MARK: - Back Stylist Recipe Card

    private func backCard(for option: StyleOption) -> some View {
        let recipe = OutfitRecipe.generate(for: option, category: category)

        return VStack(alignment: .leading, spacing: 11) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("STYLIST'S RECIPE")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .tracking(1.6)
                        .foregroundStyle(StyleTheme.accentTerracotta)

                    Text(recipe.headline)
                        .font(.system(size: 17, weight: .semibold, design: .serif))
                        .foregroundStyle(StyleTheme.primaryText)
                }

                Spacer()

                Text("Tap to flip")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(StyleTheme.secondaryText)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(StyleTheme.tagBackground))
            }

            Divider()
                .overlay(StyleTheme.border)

            recipeLine(icon: "hanger", title: "Key Piece", detail: recipe.keyPiece)
            recipeLine(icon: "square.stack.3d.down.right.fill", title: "Layering", detail: recipe.layeringTip)
            recipeLine(icon: "shoe.2.fill", title: "Footwear", detail: recipe.footwear)
            recipeLine(icon: "sparkles", title: "Detail", detail: recipe.finishingTouch)

            HStack {
                Button {
                    onOpenTripleSpin()
                } label: {
                    Label("Remix Full Look", systemImage: "wand.and.stars")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(StyleTheme.cardBackground)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(StyleTheme.primaryText))
                }
                .buttonStyle(.plain)

                Spacer()

                if let combo = tripleCombo {
                    Button {
                        onSaveCombo(combo)
                    } label: {
                        Label(
                            isComboSaved ? "Saved" : "Save Combo",
                            systemImage: isComboSaved ? "heart.fill" : "heart"
                        )
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(isComboSaved ? StyleTheme.accentTerracotta : StyleTheme.primaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(StyleTheme.tagBackground))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 2)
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

    private func recipeLine(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(StyleTheme.accentTerracotta)
                .frame(width: 18, alignment: .center)
                .padding(.top, 2)

            Text("**\(title):** \(detail)")
                .font(.system(size: 12.5, design: .rounded))
                .foregroundStyle(StyleTheme.primaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        TodaysPickCardView(
            category: .vibe,
            pick: StylePresets.defaults(for: .vibe).first,
            isSpinning: false,
            tripleCombo: nil,
            isComboSaved: false,
            onSaveCombo: { _ in },
            onOpenTripleSpin: {}
        )
    }
    .padding()
    .background(StyleTheme.background)
}
