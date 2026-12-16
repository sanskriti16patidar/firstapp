//
//  StyleModels.swift
//  StyleSpinner
//
//  Data models, Warm Linen & Mid-Vibrant Lookbook color theme, built-in presets,
//  and Indyx-inspired flat-lay editorial lookbook models.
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

// MARK: - Indyx-Inspired Flat-Lay Collage Models

/// Garment cutout silhouettes rendered on the flat-lay collage board.
enum GarmentSilhouette: String, Codable, CaseIterable {
    case blazer
    case knitSweater
    case buttonShirt
    case tee
    case trousers
    case denim
    case skirt
    case loafers
    case sneakers
    case toteBag
    case sunglasses
}

/// A single cutout piece on an Indyx-style flat-lay outfit board.
struct FlatLayPiece: Identifiable, Equatable {
    let id: String
    let silhouette: GarmentSilhouette
    let label: String
    let colorHex: String
    let accentHex: String
    let xRatio: CGFloat
    let yRatio: CGFloat
    let rotationDegrees: Double
    let scale: CGFloat
}

/// Complete editorial board configuration: flat-lay pieces, swatch palette, and stylist note.
struct EditorialLookBoard: Equatable {
    let stylistNote: String
    let swatches: [String]
    let pieces: [FlatLayPiece]

    static func board(for option: StyleOption, category: StyleCategory) -> EditorialLookBoard {
        let key = option.title.lowercased()

        if key.contains("casual chic") {
            return EditorialLookBoard(
                stylistNote: "Pair a relaxed linen blazer over a crisp tee, then anchor with tailored trousers and leather loafers.",
                swatches: ["#1F2436", "#FBF5EC", "#C48A69"],
                pieces: [
                    FlatLayPiece(id: "blazer", silhouette: .blazer, label: "Linen Blazer", colorHex: "#C48A69", accentHex: "#EFE8DD", xRatio: 0.28, yRatio: 0.30, rotationDegrees: -6, scale: 1.05),
                    FlatLayPiece(id: "trousers", silhouette: .trousers, label: "Pleated Trouser", colorHex: "#1F2436", accentHex: "#6E6862", xRatio: 0.66, yRatio: 0.42, rotationDegrees: 5, scale: 1.04),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Leather Tote", colorHex: "#3E6FE3", accentHex: "#FBF5EC", xRatio: 0.25, yRatio: 0.74, rotationDegrees: -8, scale: 0.88),
                    FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Penny Loafers", colorHex: "#1F2436", accentHex: "#F3A832", xRatio: 0.68, yRatio: 0.80, rotationDegrees: 7, scale: 0.88),
                    FlatLayPiece(id: "glasses", silhouette: .sunglasses, label: "Tortoise Frames", colorHex: "#E0533C", accentHex: "#F3A832", xRatio: 0.50, yRatio: 0.16, rotationDegrees: -4, scale: 0.78)
                ]
            )
        } else if key.contains("cozy knit") || key.contains("cozy creative") {
            return EditorialLookBoard(
                stylistNote: "Lean into lofty textures—let a soft ribbed knit drape effortlessly over straight vintage denim.",
                swatches: ["#E0533C", "#EFE8DD", "#3E6FE3"],
                pieces: [
                    FlatLayPiece(id: "knit", silhouette: .knitSweater, label: "Ribbed Crewneck", colorHex: "#E0533C", accentHex: "#FBF5EC", xRatio: 0.30, yRatio: 0.30, rotationDegrees: -5, scale: 1.05),
                    FlatLayPiece(id: "denim", silhouette: .denim, label: "Straight Denim", colorHex: "#3E6FE3", accentHex: "#EFE8DD", xRatio: 0.66, yRatio: 0.44, rotationDegrees: 6, scale: 1.02),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Canvas Carryall", colorHex: "#EFE8DD", accentHex: "#1F2436", xRatio: 0.26, yRatio: 0.74, rotationDegrees: 5, scale: 0.88),
                    FlatLayPiece(id: "shoes", silhouette: .sneakers, label: "Suede Trainers", colorHex: "#4EA374", accentHex: "#FFFFFF", xRatio: 0.67, yRatio: 0.82, rotationDegrees: -7, scale: 0.88)
                ]
            )
        } else if key.contains("black") || key.contains("monochrome") {
            return EditorialLookBoard(
                stylistNote: "Monochrome looks richest when you mix matte cotton, crisp poplin, and polished dark leather.",
                swatches: ["#1F2436", "#6E6862", "#FFFFFF"],
                pieces: [
                    FlatLayPiece(id: "blazer", silhouette: .blazer, label: "Tailored Wool Coat", colorHex: "#1F2436", accentHex: "#6E6862", xRatio: 0.29, yRatio: 0.30, rotationDegrees: -4, scale: 1.05),
                    FlatLayPiece(id: "trousers", silhouette: .trousers, label: "Wide-Leg Wool", colorHex: "#2B3042", accentHex: "#EFE8DD", xRatio: 0.67, yRatio: 0.42, rotationDegrees: 4, scale: 1.05),
                    FlatLayPiece(id: "glasses", silhouette: .sunglasses, label: "Slim Noir Shades", colorHex: "#1F2436", accentHex: "#FFFFFF", xRatio: 0.51, yRatio: 0.16, rotationDegrees: 6, scale: 0.80),
                    FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Minimal Loafers", colorHex: "#1F2436", accentHex: "#EFE8DD", xRatio: 0.66, yRatio: 0.81, rotationDegrees: -6, scale: 0.88),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Structured Bag", colorHex: "#1F2436", accentHex: "#F3A832", xRatio: 0.27, yRatio: 0.74, rotationDegrees: -6, scale: 0.86)
                ]
            )
        } else if key.contains("denim") || key.contains("vintage") || key.contains("90s") {
            return EditorialLookBoard(
                stylistNote: "Keep the wash authentic and high-rise—balance retro denim with a tucked tee and crisp sneakers.",
                swatches: ["#3E6FE3", "#FFFFFF", "#F3A832"],
                pieces: [
                    FlatLayPiece(id: "tee", silhouette: .tee, label: "Boxy White Tee", colorHex: "#FFFFFF", accentHex: "#1F2436", xRatio: 0.28, yRatio: 0.28, rotationDegrees: -7, scale: 1.0),
                    FlatLayPiece(id: "denim", silhouette: .denim, label: "90s Straight Jean", colorHex: "#3E6FE3", accentHex: "#F3A832", xRatio: 0.66, yRatio: 0.42, rotationDegrees: 5, scale: 1.06),
                    FlatLayPiece(id: "shoes", silhouette: .sneakers, label: "Retro Low-Tops", colorHex: "#E0533C", accentHex: "#FFFFFF", xRatio: 0.66, yRatio: 0.81, rotationDegrees: -5, scale: 0.90),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Shoulder Bag", colorHex: "#F3A832", accentHex: "#1F2436", xRatio: 0.27, yRatio: 0.73, rotationDegrees: 7, scale: 0.85),
                    FlatLayPiece(id: "glasses", silhouette: .sunglasses, label: "90s Oval Frames", colorHex: "#1F2436", accentHex: "#F293A2", xRatio: 0.50, yRatio: 0.16, rotationDegrees: -3, scale: 0.78)
                ]
            )
        } else if key.contains("pastel") || key.contains("blush") || key.contains("clean") {
            return EditorialLookBoard(
                stylistNote: "Soft tonal layering feels airy and intentional—finish with delicate neutral leather accessories.",
                swatches: ["#F293A2", "#EFE8DD", "#4EA374"],
                pieces: [
                    FlatLayPiece(id: "shirt", silhouette: .buttonShirt, label: "Poplin Shirt", colorHex: "#F293A2", accentHex: "#FFFFFF", xRatio: 0.29, yRatio: 0.29, rotationDegrees: -5, scale: 1.02),
                    FlatLayPiece(id: "skirt", silhouette: .skirt, label: "Bias Midi Skirt", colorHex: "#EFE8DD", accentHex: "#6E6862", xRatio: 0.67, yRatio: 0.43, rotationDegrees: 6, scale: 1.03),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Soft Mini Tote", colorHex: "#FFFFFF", accentHex: "#F293A2", xRatio: 0.26, yRatio: 0.74, rotationDegrees: -6, scale: 0.86),
                    FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Cream Flats", colorHex: "#F3EFE8", accentHex: "#1F2436", xRatio: 0.66, yRatio: 0.81, rotationDegrees: 6, scale: 0.86)
                ]
            )
        } else if key.contains("street") {
            return EditorialLookBoard(
                stylistNote: "Play with oversized volume up top and wide-leg proportion below, grounded by bold sneakers.",
                swatches: ["#1F2436", "#4EA374", "#E0533C"],
                pieces: [
                    FlatLayPiece(id: "knit", silhouette: .knitSweater, label: "Heavyweight Hoodie", colorHex: "#4EA374", accentHex: "#1F2436", xRatio: 0.29, yRatio: 0.30, rotationDegrees: -6, scale: 1.05),
                    FlatLayPiece(id: "trousers", silhouette: .trousers, label: "Parachute Pant", colorHex: "#1F2436", accentHex: "#EFE8DD", xRatio: 0.66, yRatio: 0.43, rotationDegrees: 5, scale: 1.04),
                    FlatLayPiece(id: "shoes", silhouette: .sneakers, label: "Statement Runners", colorHex: "#E0533C", accentHex: "#FFFFFF", xRatio: 0.66, yRatio: 0.81, rotationDegrees: -8, scale: 0.92),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Crossbody Tote", colorHex: "#F3A832", accentHex: "#1F2436", xRatio: 0.27, yRatio: 0.74, rotationDegrees: 6, scale: 0.86)
                ]
            )
        } else if key.contains("parisian") || key.contains("luxury") || key.contains("cream") || key.contains("camel") {
            return EditorialLookBoard(
                stylistNote: "Effortless Left Bank tailoring: half-tuck crisp shirting into warm neutrals and skip overt logos.",
                swatches: ["#F3A832", "#FBF5EC", "#1F2436"],
                pieces: [
                    FlatLayPiece(id: "shirt", silhouette: .buttonShirt, label: "Silk Button-Down", colorHex: "#FFFFFF", accentHex: "#EFE8DD", xRatio: 0.28, yRatio: 0.29, rotationDegrees: -5, scale: 1.02),
                    FlatLayPiece(id: "trousers", silhouette: .trousers, label: "Camel Tailored Pant", colorHex: "#F3A832", accentHex: "#6E6862", xRatio: 0.67, yRatio: 0.43, rotationDegrees: 5, scale: 1.04),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Cognac Shoulder", colorHex: "#E0533C", accentHex: "#FBF5EC", xRatio: 0.27, yRatio: 0.74, rotationDegrees: -7, scale: 0.86),
                    FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Espresso Loafer", colorHex: "#1F2436", accentHex: "#F3A832", xRatio: 0.67, yRatio: 0.81, rotationDegrees: 6, scale: 0.88),
                    FlatLayPiece(id: "glasses", silhouette: .sunglasses, label: "Acetate Frames", colorHex: "#1F2436", accentHex: "#F3A832", xRatio: 0.50, yRatio: 0.16, rotationDegrees: -3, scale: 0.78)
                ]
            )
        } else if key.contains("sage") || key.contains("terracotta") || key.contains("linen") {
            return EditorialLookBoard(
                stylistNote: "Earthy organic tones shine in breathable weaves—repeat your accent shade in the bag or shoe.",
                swatches: ["#4EA374", "#E0533C", "#FBF5EC"],
                pieces: [
                    FlatLayPiece(id: "shirt", silhouette: .buttonShirt, label: "Linen Overshirt", colorHex: "#4EA374", accentHex: "#FBF5EC", xRatio: 0.29, yRatio: 0.29, rotationDegrees: -6, scale: 1.03),
                    FlatLayPiece(id: "trousers", silhouette: .trousers, label: "Ecru Relaxed Pant", colorHex: "#EFE8DD", accentHex: "#6E6862", xRatio: 0.67, yRatio: 0.43, rotationDegrees: 5, scale: 1.04),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Terracotta Tote", colorHex: "#E0533C", accentHex: "#FBF5EC", xRatio: 0.27, yRatio: 0.74, rotationDegrees: -5, scale: 0.88),
                    FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Woven Mules", colorHex: "#F3A832", accentHex: "#1F2436", xRatio: 0.67, yRatio: 0.81, rotationDegrees: 7, scale: 0.86)
                ]
            )
        }

        // Dynamic editorial collage for custom user-added options
        let palette = ["#E0533C", "#3E6FE3", "#4EA374", "#F3A832", "#F293A2"]
        let seed = abs(option.title.unicodeScalars.reduce(0) { ($0 &* 31) &+ Int($1.value) })
        let topHex = palette[seed % palette.count]
        let bottomHex = category == .colorPalette ? palette[(seed + 1) % palette.count] : "#1F2436"
        let accentHex = palette[(seed + 2) % palette.count]

        return EditorialLookBoard(
            stylistNote: "Anchor your silhouette around \(option.title), balancing structure with one bold accent piece.",
            swatches: [topHex, bottomHex, accentHex],
            pieces: [
                FlatLayPiece(id: "top", silhouette: .blazer, label: option.title, colorHex: topHex, accentHex: "#FFFFFF", xRatio: 0.29, yRatio: 0.30, rotationDegrees: -5, scale: 1.02),
                FlatLayPiece(id: "bottom", silhouette: .trousers, label: "Tailored Bottom", colorHex: bottomHex, accentHex: "#EFE8DD", xRatio: 0.67, yRatio: 0.43, rotationDegrees: 5, scale: 1.04),
                FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Everyday Tote", colorHex: accentHex, accentHex: "#FFFFFF", xRatio: 0.27, yRatio: 0.74, rotationDegrees: -6, scale: 0.86),
                FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Editorial Shoes", colorHex: "#1F2436", accentHex: "#EFE8DD", xRatio: 0.67, yRatio: 0.81, rotationDegrees: 6, scale: 0.88)
            ]
        )
    }
}

/// A saved Indyx-style flat-lay lookbook entry in the user's archive.
struct SavedLookBoard: Identifiable, Codable, Equatable {
    let id: UUID
    let createdAt: Date
    let title: String
    let category: StyleCategory
    let tags: [String]
    let swatches: [String]
    let stylistNote: String

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        title: String,
        category: StyleCategory,
        tags: [String],
        swatches: [String],
        stylistNote: String
    ) {
        self.id = id
        self.createdAt = createdAt
        self.title = title
        self.category = category
        self.tags = tags
        self.swatches = swatches
        self.stylistNote = stylistNote
    }
}

/// Logged daily look displayed on the Indyx-inspired 7-day Outfit Calendar strip.
struct LoggedDayLook: Codable, Equatable {
    let dayKey: String
    let title: String
    let primaryHex: String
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
