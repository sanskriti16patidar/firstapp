//
//  LookbookArchiveSheet.swift
//  StyleSpinner
//
//  Indyx-inspired 2-column editorial Lookbook grid displaying saved flat-lay
//  outfit boards, color swatches, and stylist notes.
//

import SwiftUI

struct LookbookArchiveSheet: View {
    @Bindable var store: StyleStore
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                StyleTheme.background
                    .ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        headerBanner

                        if store.savedBoards.isEmpty {
                            emptyStateCard
                        } else {
                            LazyVGrid(columns: columns, spacing: 14) {
                                ForEach(store.savedBoards) { board in
                                    lookbookGridCard(board)
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Lookbook")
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

    private var headerBanner: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("CURATED ARCHIVE")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(1.6)
                .foregroundStyle(StyleTheme.accentTerracotta)

            Text("Your Saved Lookbook")
                .font(.system(size: 24, weight: .semibold, design: .serif))
                .foregroundStyle(StyleTheme.primaryText)
        }
    }

    private var emptyStateCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 28))
                .foregroundStyle(StyleTheme.secondaryText)

            Text("Your Lookbook is empty")
                .font(.system(size: 18, weight: .semibold, design: .serif))
                .foregroundStyle(StyleTheme.primaryText)

            Text("Spin the wheel and tap Save Look to collect your favorite flat-lay boards here.")
                .font(.system(size: 13.5, design: .rounded))
                .foregroundStyle(StyleTheme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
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

    private func lookbookGridCard(_ saved: SavedLookBoard) -> some View {
        let dummyOption = StyleOption(title: saved.title, tags: saved.tags, symbolName: saved.category.symbolName)
        let editorial = EditorialLookBoard.board(for: dummyOption, category: saved.category)

        return VStack(alignment: .leading, spacing: 10) {
            // Mini flat-lay thumbnail preview
            ZStack {
                StyleTheme.background

                ForEach(editorial.pieces.prefix(4)) { piece in
                    FlatLayGarmentView(
                        silhouette: piece.silhouette,
                        fillColor: Color(hex: piece.colorHex),
                        accentColor: Color(hex: piece.accentHex),
                        showLabel: false,
                        label: piece.label
                    )
                    .scaleEffect(0.55)
                    .rotationEffect(.degrees(piece.rotationDegrees))
                    .offset(
                        x: (piece.xRatio - 0.5) * 110,
                        y: (piece.yRatio - 0.5) * 105
                    )
                }

                VStack {
                    HStack {
                        Spacer()
                        Button {
                            store.deleteSavedBoard(saved)
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(StyleTheme.secondaryText)
                                .frame(width: 22, height: 22)
                                .background(Circle().fill(StyleTheme.cardBackground.opacity(0.9)))
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                }
                .padding(7)
            }
            .frame(height: 132)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(StyleTheme.border, lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(saved.category.rawValue.uppercased())
                    .font(.system(size: 9.5, weight: .bold, design: .rounded))
                    .tracking(1.1)
                    .foregroundStyle(StyleTheme.accentTerracotta)

                Text(saved.title)
                    .font(.system(size: 16, weight: .semibold, design: .serif))
                    .foregroundStyle(StyleTheme.primaryText)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    ForEach(saved.swatches, id: \.self) { hex in
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 10, height: 10)
                            .overlay(Circle().stroke(StyleTheme.border, lineWidth: 0.75))
                    }
                    Spacer()
                    Text(saved.createdAt.formatted(.dateTime.month(.abbreviated).day()))
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(StyleTheme.secondaryText)
                }
                .padding(.top, 2)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(StyleTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
}

#Preview {
    LookbookArchiveSheet(store: StyleStore())
}
