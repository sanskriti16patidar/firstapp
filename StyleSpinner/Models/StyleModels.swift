//
//  StyleModels.swift
//  StyleSpinner
//
//  Data models, Warm Linen & Mid-Vibrant Lookbook color theme, and built-in style presets.
//

import SwiftUI

extension Color {
    /// Creates a SwiftUI Color from a 6-digit hex string (e.g. "#FBF5EC" or "FBF5EC").
    init(hex: String) {
        let sanitized = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        var rgbValue: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&rgbValue)

        let red = Double((rgbValue >> 16) & 0xFF) / 255.0
        let green = Double((rgbValue >> 8) & 0xFF) / 255.0
        let blue = Double(rgbValue & 0xFF) / 255.0

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: 1.0)
    }
}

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

/// Warm Linen & Mid-Vibrant Lookbook theme tokens and wheel slice palette.
enum StyleTheme {
    // Warm Linen main screen background (#FBF5EC)
    static let background = Color(hex: "#FBF5EC")
    // Crisp White elevated card & container surface (#FFFFFF)
    static let cardBackground = Color(hex: "#FFFFFF")
    // Warm Sand segmented pill & input container surface (#EFE8DD)
    static let subtleSurface = Color(hex: "#EFE8DD")
    // Soft Linen-Sand tag background (#F3EFE8)
    static let tagBackground = Color(hex: "#F3EFE8")
    // Warm subtle hairline border (#EFE8DD)
    static let border = Color(hex: "#EFE8DD")
    // Deep Ink Navy primary text, active pill & active checkmarks (#1F2436)
    static let primaryText = Color(hex: "#1F2436")
    // Warm Slate secondary text & subtitles (#6E6862)
    static let secondaryText = Color(hex: "#6E6862")
    // Warm Terracotta Red accent & top pointer fill (#E0533C)
    static let accentTerracotta = Color(hex: "#E0533C")
    // Fresh Pistachio Green add (+) action button fill (#4EA374)
    static let addButtonGreen = Color(hex: "#4EA374")

    /// Wheel slice fill and contrasting label text pair.
    struct SliceAppearance {
        let fill: Color
        let text: Color
    }

    static let slicePalette: [SliceAppearance] = [
        // 1. Warm Terracotta Red (#E0533C) with #FFFFFF label text
        SliceAppearance(
            fill: Color(hex: "#E0533C"),
            text: Color(hex: "#FFFFFF")
        ),
        // 2. French Cobalt Blue (#3E6FE3) with #FFFFFF label text
        SliceAppearance(
            fill: Color(hex: "#3E6FE3"),
            text: Color(hex: "#FFFFFF")
        ),
        // 3. Sunlit Marigold (#F3A832) with #1F2436 label text
        SliceAppearance(
            fill: Color(hex: "#F3A832"),
            text: Color(hex: "#1F2436")
        ),
        // 4. Fresh Pistachio Green (#4EA374) with #1F2436 label text
        SliceAppearance(
            fill: Color(hex: "#4EA374"),
            text: Color(hex: "#1F2436")
        ),
        // 5. Warm Rose Blush (#F293A2) with #1F2436 label text
        SliceAppearance(
            fill: Color(hex: "#F293A2"),
            text: Color(hex: "#1F2436")
        ),
        // 6. Deep Ink Navy (#1F2436) with #FFFFFF label text
        SliceAppearance(
            fill: Color(hex: "#1F2436"),
            text: Color(hex: "#FFFFFF")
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
