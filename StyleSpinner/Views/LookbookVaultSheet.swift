//
//  LookbookVaultSheet.swift
//  StyleSpinner
//
//  Editorial Closet Vault & Style DNA analytics sheet displaying spin streak,
//  wardrobe persona, saved combos, and instant Lookbook poster sharing.
//

import SwiftUI

struct LookbookVaultSheet: View {
    @Bindable var store: StyleStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                StyleTheme.background
                    .ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 18) {
                        statsGrid
                        styleDNACard
                        savedLooksSection
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Lookbook Vault")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(StyleTheme.primaryText)
                }
            }
        }
    }

    // MARK: - Stats & Persona

    private var statsGrid: some View {
        HStack(spacing: 12) {
            statTile(
                icon: "flame.fill",
                color: Color(hex: "#E0533C"),
                value: "\(store.spinStreak)d",
                label: "Streak"
            )
            statTile(
                icon: "arrow.triangle.2.circlepath",
                color: Color(hex: "#3E6FE3"),
                value: "\(store.totalSpins)",
                label: "Total Spins"
            )
            statTile(
                icon: "crown.fill",
                color: Color(hex: "#4EA374"),
                value: "\(store.savedLooks.count)",
                label: "Saved Looks"
            )
        }
    }

    private func statTile(icon: String, color: Color, value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(color)

            Text(value)
                .font(.system(size: 22, weight: .bold, design: .serif))
                .foregroundStyle(StyleTheme.primaryText)

            Text(label)
                .font(.system(size: 11.5, weight: .medium, design: .rounded))
                .foregroundStyle(StyleTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(StyleTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }

    // MARK: - Style DNA Card

    private var styleDNACard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("STYLE DNA")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .tracking(1.6)
                        .foregroundStyle(StyleTheme.accentTerracotta)

                    Text(store.stylePersona)
                        .font(.system(size: 20, weight: .semibold, design: .serif))
                        .foregroundStyle(StyleTheme.primaryText)
                }

                Spacer()

                Image(systemName: "sparkles")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(10)
                    .background(Circle().fill(StyleTheme.tagBackground))
            }

            if let topPalette = mostFrequentPalette {
                Text("Signature Palette: **\(topPalette)**")
                    .font(.system(size: 13.5, design: .rounded))
                    .foregroundStyle(StyleTheme.secondaryText)
            } else {
                Text("Use Triple Spin or save looks to unlock your personalized Style DNA.")
                    .font(.system(size: 13.5, design: .rounded))
                    .foregroundStyle(StyleTheme.secondaryText)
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

    private var mostFrequentPalette: String? {
        guard !store.savedLooks.isEmpty else { return nil }
        let counts = Dictionary(grouping: store.savedLooks, by: \.palette).mapValues(\.count)
        return counts.max(by: { $0.value < $1.value })?.key
    }

    // MARK: - Saved Looks List

    private var savedLooksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Saved Looks")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(StyleTheme.primaryText)

            if store.savedLooks.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "hanger")
                        .font(.system(size: 28))
                        .foregroundStyle(StyleTheme.secondaryText)

                    Text("No saved combos yet")
                        .font(.system(size: 16, weight: .semibold, design: .serif))
                        .foregroundStyle(StyleTheme.primaryText)

                    Text("Launch Triple Spin to generate a full outfit, vibe & color palette combo.")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(StyleTheme.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(StyleTheme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(StyleTheme.border, lineWidth: 1)
                )
            } else {
                ForEach(store.savedLooks) { look in
                    savedLookRow(look)
                }
            }
        }
    }

    private func savedLookRow(_ look: SavedLook) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(look.outfit)
                    .font(.system(size: 18, weight: .semibold, design: .serif))
                    .foregroundStyle(StyleTheme.primaryText)

                Spacer()

                Text("\(look.matchScore)%")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(StyleTheme.accentTerracotta)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(StyleTheme.tagBackground))

                Button {
                    store.deleteSavedLook(look)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(StyleTheme.secondaryText)
                        .padding(6)
                }
                .buttonStyle(.plain)
            }

            Text("\(look.vibe)  •  \(look.palette)")
                .font(.system(size: 13.5, weight: .medium, design: .rounded))
                .foregroundStyle(StyleTheme.secondaryText)

            HStack(spacing: 6) {
                ForEach(look.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(StyleTheme.primaryText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(StyleTheme.tagBackground))
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(StyleTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
}
