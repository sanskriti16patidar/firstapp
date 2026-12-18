//
//  ModelLookPreviewView.swift
//  StyleSpinner
//
//  Clean editorial on-model lookbook image preview and full-screen inspection modal,
//  showing how the selected outfit drapes on a model alongside its key garment pieces.
//

import SwiftUI
import UIKit

struct ModelLookPreviewView: View {
    let title: String
    let board: EditorialLookBoard
    var customImageProvider: ((String) -> UIImage?)? = nil
    var onRestyle: (() -> Void)? = nil

    @State private var showFullScreen: Bool = false

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Color(hex: "#F2ECE0")

                Image(board.modelLookAssetName)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                VStack {
                    HStack {
                        HStack(spacing: 6) {
                            HStack(spacing: 4) {
                                ForEach(board.swatches, id: \.self) { hex in
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 10, height: 10)
                                        .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 0.75))
                                }
                            }

                            Text("ON MODEL")
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                .tracking(0.6)
                                .foregroundStyle(Color.white.opacity(0.92))
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(StyleTheme.specimenInk.opacity(0.88)))
                        .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.75))

                        Spacer()

                        HStack(spacing: 6) {
                            if let onRestyle {
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                        onRestyle()
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "wand.and.stars")
                                            .font(.system(size: 10.5, weight: .medium))
                                        Text("Restyle")
                                            .font(.system(size: 10.5, weight: .medium))
                                    }
                                    .foregroundStyle(Color.white)
                                    .padding(.horizontal, 9)
                                    .frame(height: 26)
                                    .background(Capsule().fill(StyleTheme.specimenInk.opacity(0.88)))
                                    .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.75))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Restyle outfit pairing")
                            }

                            Button {
                                showFullScreen = true
                            } label: {
                                Image(systemName: "arrow.up.left.and.arrow.down.right")
                                    .font(.system(size: 10.5, weight: .semibold))
                                    .foregroundStyle(Color.white)
                                    .frame(width: 26, height: 26)
                                    .background(Circle().fill(StyleTheme.specimenInk.opacity(0.88)))
                                    .overlay(Circle().stroke(Color.white.opacity(0.16), lineWidth: 0.75))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Expand full-length model preview")
                        }
                    }
                    .padding(10)

                    Spacer()
                }
            }
            .aspectRatio(3.0 / 4.0, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(StyleTheme.border, lineWidth: 0.75)
            )
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .onTapGesture {
                showFullScreen = true
            }

            Text("Tap photo to expand full-length model preview")
                .font(.system(size: 11, weight: .regular))
                .foregroundStyle(StyleTheme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .sheet(isPresented: $showFullScreen) {
            ModelLookFullScreenSheet(
                title: title,
                board: board,
                customImageProvider: customImageProvider
            )
        }
    }
}

struct ModelLookFullScreenSheet: View {
    let title: String
    let board: EditorialLookBoard
    var customImageProvider: ((String) -> UIImage?)? = nil
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    ZStack {
                        Color(hex: "#F2ECE0")

                        Image(board.modelLookAssetName)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .aspectRatio(3.0 / 4.0, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(StyleTheme.border, lineWidth: 0.85)
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("ON-MODEL LOOKBOOK")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .tracking(1.1)
                                .foregroundStyle(StyleTheme.secondaryText)

                            Spacer()

                            HStack(spacing: 5) {
                                ForEach(board.swatches, id: \.self) { hex in
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        .fill(Color(hex: hex))
                                        .frame(width: 14, height: 14)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                .stroke(StyleTheme.border, lineWidth: 0.75)
                                        )
                                }
                            }
                        }

                        Text(title)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .tracking(-0.4)
                            .foregroundStyle(StyleTheme.primaryText)

                        Text("“\(board.stylistNote)”")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(StyleTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("PIECES IN THIS LOOK")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(StyleTheme.secondaryText)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(board.pieces) { piece in
                                    VStack(spacing: 6) {
                                        if let fileName = piece.customImageFileName,
                                           let customImage = customImageProvider?(fileName) {
                                            Image(uiImage: customImage)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 54, height: 54)
                                        } else {
                                            Image(piece.silhouette.assetName)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 54, height: 54)
                                        }

                                        Text(piece.label)
                                            .font(.system(size: 10.5, weight: .medium, design: .rounded))
                                            .foregroundStyle(StyleTheme.primaryText)
                                            .lineLimit(1)
                                    }
                                    .frame(width: 96)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(StyleTheme.cardBackground)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(StyleTheme.border, lineWidth: 0.75)
                                    )
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(StyleTheme.background.ignoresSafeArea())
            .navigationTitle("Model Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(StyleTheme.specimenInk)
                    }
                }
            }
        }
        .preferredColorScheme(.light)
    }
}

#Preview("On Model - Parisian Trench") {
    let sample = StylePresets.defaults(for: .dailyOutfit)[1]
    ModelLookPreviewView(
        title: sample.title,
        board: EditorialLookBoard.board(for: sample, category: .dailyOutfit),
        onRestyle: {}
    )
    .padding(20)
    .background(StyleTheme.cardBackground)
    .preferredColorScheme(.light)
}

#Preview("Full Screen Lookbook Sheet") {
    let sample = StylePresets.defaults(for: .dailyOutfit)[0]
    ModelLookFullScreenSheet(
        title: sample.title,
        board: EditorialLookBoard.board(for: sample, category: .dailyOutfit)
    )
}
