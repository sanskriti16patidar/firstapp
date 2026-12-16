//
//  StyleModels.swift
//  StyleSpinner
//
//  Data models, curated editorial color palette, and built-in style presets.
//

import SwiftUI

/// The three built-in fashion decision categories shown in the top segmented switcher.
enum StyleCategory: String, CaseIterable, Identifiable, Codable {
    case dailyOutfit = "Daily Outfit"
    case vibe = "Vibe"
    case colorPalette = "Color Palette"

    var id: String { rawValue }

    /// Default SF Symbol shown on the Today's Pick card for each category.
    var symbolName: String {
        switch self {
        case .dailyOutfit:
            return "tshirt.fill"
        case .vibe:
            return "sparkles"
        case .colorPalette:
            return "paintpalette.fill"
        }
    }
}

/// A single option slice on the spinning wheel and row in the Customize Options list.
struct StyleOption: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var isEnabled: Bool
    var tags: [String]
    var symbolName: String

    init(
        id: UUID = UUID(),
        title: String,
        isEnabled: Bool = true,
        tags: [String] = ["Curated", "Effortless", "Ready"],
        symbolName: String = "sparkles"
    ) {
        self.id = id
        self.title = title
        self.isEnabled = isEnabled
        self.tags = tags
        self.symbolName = symbolName
    }
}

/// Editorial theme tokens and muted wheel slice colors inspired by minimalist wardrobe apps.
enum StyleTheme {
    // Warm off-white/cream canvas (#FAF8F5)
    static let background = Color(red: 250 / 255, green: 248 / 255, blue: 245 / 255)
    // Crisp card surface
    static let cardBackground = Color(red: 255 / 255, green: 254 / 255, blue: 252 / 255)
    // Soft pill / nested surface
    static let subtleSurface = Color(red: 242 / 255, green: 238 / 255, blue: 232 / 255)
    // Warm hairline border
    static let border = Color(red: 232 / 255, green: 226 / 255, blue: 217 / 255)
    // Primary dark charcoal ink (#22201E)
    static let primaryText = Color(red: 34 / 255, green: 32 / 255, blue: 30 / 255)
    // Secondary warm stone text
    static let secondaryText = Color(red: 112 / 255, green: 105 / 255, blue: 98 / 255)
    // Accent terracotta
    static let accentTerracotta = Color(red: 196 / 255, green: 126 / 255, blue: 101 / 255)

    /// Curated muted pastel and editorial wheel slice colors.
    struct SliceAppearance {
        let fill: Color
        let text: Color
    }

    static let slicePalette: [SliceAppearance] = [
        // Sage
        SliceAppearance(
            fill: Color(red: 158 / 255, green: 178 / 255, blue: 157 / 255),
            text: primaryText
        ),
        // Terracotta
        SliceAppearance(
            fill: Color(red: 204 / 255, green: 135 / 255, blue: 111 / 255),
            text: Color(red: 253 / 255, green: 251 / 255, blue: 248 / 255)
        ),
        // Dusty Blue
        SliceAppearance(
            fill: Color(red: 142 / 255, green: 166 / 255, blue: 184 / 255),
            text: primaryText
        ),
        // Soft Blush
        SliceAppearance(
            fill: Color(red: 219 / 255, green: 180 / 255, blue: 176 / 255),
            text: primaryText
        ),
        // Warm Sand
        SliceAppearance(
            fill: Color(red: 217 / 255, green: 198 / 255, blue: 169 / 255),
            text: primaryText
        ),
        // Charcoal
        SliceAppearance(
            fill: Color(red: 70 / 255, green: 67 / 255, blue: 64 / 255),
            text: Color(red: 250 / 255, green: 248 / 255, blue: 245 / 255)
        ),
        // Muted Olive (for extra custom options)
        SliceAppearance(
            fill: Color(red: 173 / 255, green: 172 / 255, blue: 138 / 255),
            text: primaryText
        ),
        // Warm Taupe (for extra custom options)
        SliceAppearance(
            fill: Color(red: 173 / 255, green: 148 / 255, blue: 134 / 255),
            text: Color(red: 253 / 255, green: 251 / 255, blue: 248 / 255)
        )
    ]

    /// Returns a curated appearance for slice index `index` while avoiding adjacent color clashes.
    static func sliceAppearance(at index: Int, totalCount: Int) -> SliceAppearance {
        let paletteCount = slicePalette.count
        var colorIndex = index % paletteCount
        // Prevent the last slice from sharing the same color as slice 0 when totalCount wraps.
        if totalCount > 1 && index == totalCount - 1 && colorIndex == 0 {
            colorIndex = 1
        }
        return slicePalette[colorIndex]
    }
}

/// Built-in default presets for each category.
enum StylePresets {
    static func defaults(for category: StyleCategory) -> [StyleOption] {
        switch category {
        case .dailyOutfit:
            return [
                StyleOption(
                    title: "Casual Chic",
                    tags: ["Relaxed", "Polished", "Everyday"],
                    symbolName: "tshirt.fill"
                ),
                StyleOption(
                    title: "Cozy Knit",
                    tags: ["Textured", "Warm", "Layered"],
                    symbolName: "cloud.fill"
                ),
                StyleOption(
                    title: "Minimalist Black",
                    tags: ["Sleek", "Timeless", "Tailored"],
                    symbolName: "square.stack.3d.up.fill"
                ),
                StyleOption(
                    title: "Vintage Denim",
                    tags: ["Classic", "Effortless", "Relaxed"],
                    symbolName: "tag.fill"
                ),
                StyleOption(
                    title: "Soft Pastel",
                    tags: ["Airy", "Fresh", "Playful"],
                    symbolName: "sun.max.fill"
                ),
                StyleOption(
                    title: "Streetwear",
                    tags: ["Oversized", "Cool", "Statement"],
                    symbolName: "shoeprints.fill"
                )
            ]

        case .vibe:
            return [
                StyleOption(
                    title: "Effortless Parisian",
                    tags: ["Chic", "Undone", "Classic"],
                    symbolName: "sparkles"
                ),
                StyleOption(
                    title: "Clean Girl",
                    tags: ["Minimal", "Sleek", "Fresh"],
                    symbolName: "drop.fill"
                ),
                StyleOption(
                    title: "90s Vintage",
                    tags: ["Retro", "Cool", "Nostalgic"],
                    symbolName: "camera.fill"
                ),
                StyleOption(
                    title: "Quiet Luxury",
                    tags: ["Refined", "Neutral", "Elevated"],
                    symbolName: "crown.fill"
                ),
                StyleOption(
                    title: "Cozy Creative",
                    tags: ["Artsy", "Soft", "Expressive"],
                    symbolName: "paintbrush.fill"
                ),
                StyleOption(
                    title: "Bold Monochrome",
                    tags: ["Sharp", "Contrast", "Modern"],
                    symbolName: "circle.lefthalf.filled"
                )
            ]

        case .colorPalette:
            return [
                StyleOption(
                    title: "Cream & Camel",
                    tags: ["Warm", "Tonal", "Soft"],
                    symbolName: "paintpalette.fill"
                ),
                StyleOption(
                    title: "All Black",
                    tags: ["Sharp", "Sleek", "Effortless"],
                    symbolName: "moon.fill"
                ),
                StyleOption(
                    title: "Sage & White",
                    tags: ["Crisp", "Organic", "Calm"],
                    symbolName: "leaf.fill"
                ),
                StyleOption(
                    title: "Denim & Grey",
                    tags: ["Balanced", "Casual", "Cool"],
                    symbolName: "swatchpalette.fill"
                ),
                StyleOption(
                    title: "Terracotta & Linen",
                    tags: ["Earthy", "Sunlit", "Relaxed"],
                    symbolName: "sun.horizon.fill"
                ),
                StyleOption(
                    title: "Blush & Navy",
                    tags: ["Romantic", "Tailored", "Polished"],
                    symbolName: "heart.fill"
                )
            ]
        }
    }

    static var allDefaults: [StyleCategory: [StyleOption]] {
        Dictionary(uniqueKeysWithValues: StyleCategory.allCases.map { ($0, defaults(for: $0)) })
    }
}
