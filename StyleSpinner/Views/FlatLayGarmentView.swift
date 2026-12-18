//
//  FlatLayGarmentView.swift
//  StyleSpinner
//
//  Renders real transparent studio-lit flat-lay garment photography cutouts and
//  user-imported Vision subject-lifted wardrobe pieces with realistic cutout shadows.
//

import SwiftUI
import UIKit

struct FlatLayGarmentView: View {
    let silhouette: GarmentSilhouette
    var customImage: UIImage? = nil
    let showLabel: Bool
    let label: String
    var onRemove: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 4) {
            ZStack(alignment: .topTrailing) {
                garmentImage
                    .shadow(color: Color.black.opacity(0.22), radius: 10, x: 2, y: 6)
                    .shadow(color: Color.black.opacity(0.08), radius: 2, x: 0, y: 1)

                if let onRemove {
                    Button(action: onRemove) {
                        Image(systemName: "xmark")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundStyle(Color.white)
                            .frame(width: 18, height: 18)
                            .background(Circle().fill(StyleTheme.specimenInk.opacity(0.88)))
                    }
                    .buttonStyle(.plain)
                    .offset(x: 4, y: -4)
                    .accessibilityLabel("Remove \(label)")
                }
            }

            if showLabel {
                Text(label)
                    .font(.system(size: 9.5, weight: .medium))
                    .tracking(-0.1)
                    .foregroundStyle(StyleTheme.specimenInk)
                    .lineLimit(1)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2.5)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.92))
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.black.opacity(0.10), lineWidth: 0.65)
                    )
            }
        }
    }

    @ViewBuilder
    private var garmentImage: some View {
        if let customImage {
            Image(uiImage: customImage)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 96, maxHeight: 108)
        } else {
            Image(silhouette.assetName)
                .resizable()
                .scaledToFit()
                .frame(
                    width: silhouette.frameSize.width,
                    height: silhouette.frameSize.height
                )
        }
    }
}

#Preview {
    HStack(spacing: 20) {
        FlatLayGarmentView(silhouette: .blazer, showLabel: true, label: "Linen Blazer")
        FlatLayGarmentView(silhouette: .trousers, showLabel: true, label: "Pleated Trouser")
        FlatLayGarmentView(silhouette: .loafers, showLabel: true, label: "Penny Loafers", onRemove: {})
    }
    .padding(24)
    .background(StyleTheme.background)
    .preferredColorScheme(.light)
}
