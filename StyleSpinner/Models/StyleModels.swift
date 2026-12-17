//
//  StyleModels.swift
//  StyleSpinner
//
//  Data models, Warm Linen editorial theme & Atelier Dial palette, built-in presets,
//  and Indyx-inspired flat-lay studio cutout models.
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

/// The three built-in fashion decision categories shown in the top editorial switcher.
enum StyleCategory: String, CaseIterable, Identifiable, Codable {
    case dailyOutfit = "Daily Outfit"
    case vibe = "Vibe"
    case colorPalette = "Color Palette"

    var id: String { rawValue }

    /// Default SF Symbol shown on the Today's Pick spread for each category.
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

/// A single option slice on the spinning dial and row in the Customize Options list.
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

/// Studio garment cutout assets bundled in Assets.xcassets.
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

    /// Asset catalog image name for crisp transparent flat-lay photography.
    var assetName: String {
        switch self {
        case .blazer:
            return "garment_blazer"
        case .knitSweater:
            return "garment_knit"
        case .buttonShirt:
            return "garment_shirt"
        case .tee:
            return "garment_tee"
        case .trousers:
            return "garment_trousers"
        case .denim:
            return "garment_denim"
        case .skirt:
            return "garment_skirt"
        case .loafers:
            return "garment_loafers"
        case .sneakers:
            return "garment_sneakers"
        case .toteBag:
            return "garment_tote"
        case .sunglasses:
            return "garment_sunglasses"
        }
    }

    /// Editorial display dimensions tuned to prevent label collisions on the collage board.
    var frameSize: CGSize {
        switch self {
        case .blazer:
            return CGSize(width: 86, height: 96)
        case .knitSweater:
            return CGSize(width: 88, height: 90)
        case .buttonShirt:
            return CGSize(width: 82, height: 96)
        case .tee:
            return CGSize(width: 84, height: 74)
        case .trousers:
            return CGSize(width: 66, height: 98)
        case .denim:
            return CGSize(width: 58, height: 98)
        case .skirt:
            return CGSize(width: 72, height: 94)
        case .loafers:
            return CGSize(width: 56, height: 70)
        case .sneakers:
            return CGSize(width: 62, height: 72)
        case .toteBag:
            return CGSize(width: 62, height: 76)
        case .sunglasses:
            return CGSize(width: 50, height: 46)
        }
    }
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
    let customImageFileName: String?

    init(
        id: String,
        silhouette: GarmentSilhouette,
        label: String,
        colorHex: String,
        accentHex: String,
        xRatio: CGFloat,
        yRatio: CGFloat,
        rotationDegrees: Double,
        scale: CGFloat,
        customImageFileName: String? = nil
    ) {
        self.id = id
        self.silhouette = silhouette
        self.label = label
        self.colorHex = colorHex
        self.accentHex = accentHex
        self.xRatio = xRatio
        self.yRatio = yRatio
        self.rotationDegrees = rotationDegrees
        self.scale = scale
        self.customImageFileName = customImageFileName
    }
}

/// A user-imported wardrobe photo with background lifted via Apple Vision.
struct ClosetPhotoPiece: Identifiable, Codable, Equatable {
    let id: UUID
    var label: String
    let fileName: String
    let createdAt: Date

    init(
        id: UUID = UUID(),
        label: String,
        fileName: String,
        createdAt: Date = .now
    ) {
        self.id = id
        self.label = label
        self.fileName = fileName
        self.createdAt = createdAt
    }

    func asFlatLayPiece(index: Int) -> FlatLayPiece {
        let positions: [(CGFloat, CGFloat, Double)] = [
            (0.49, 0.50, -4),
            (0.32, 0.58, 5),
            (0.68, 0.62, -6),
            (0.46, 0.34, 4)
        ]
        let slot = positions[index % positions.count]
        return FlatLayPiece(
            id: "closet-\(id.uuidString)",
            silhouette: .blazer,
            label: label,
            colorHex: "#EFE8DD",
            accentHex: "#1F2436",
            xRatio: slot.0,
            yRatio: slot.1,
            rotationDegrees: slot.2,
            scale: 1.0,
            customImageFileName: fileName
        )
    }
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
                stylistNote: "Pair a relaxed linen blazer over crisp shirting, then anchor with pleated trousers and espresso loafers.",
                swatches: ["#1F2436", "#FBF5EC", "#C48A69"],
                pieces: [
                    FlatLayPiece(id: "blazer", silhouette: .blazer, label: "Linen Blazer", colorHex: "#C48A69", accentHex: "#EFE8DD", xRatio: 0.25, yRatio: 0.34, rotationDegrees: -4, scale: 1.0),
                    FlatLayPiece(id: "trousers", silhouette: .trousers, label: "Pleated Trouser", colorHex: "#1F2436", accentHex: "#6E6862", xRatio: 0.74, yRatio: 0.36, rotationDegrees: 4, scale: 1.0),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Leather Tote", colorHex: "#C48A69", accentHex: "#FBF5EC", xRatio: 0.25, yRatio: 0.77, rotationDegrees: -5, scale: 0.94),
                    FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Penny Loafers", colorHex: "#3D2B24", accentHex: "#F3A832", xRatio: 0.73, yRatio: 0.79, rotationDegrees: 5, scale: 0.92),
                    FlatLayPiece(id: "glasses", silhouette: .sunglasses, label: "Tortoise Frames", colorHex: "#3D2B24", accentHex: "#C48A69", xRatio: 0.50, yRatio: 0.20, rotationDegrees: -3, scale: 0.90)
                ]
            )
        } else if key.contains("cozy knit") || key.contains("cozy creative") {
            return EditorialLookBoard(
                stylistNote: "Lean into lofty textures—let a ribbed cream knit drape effortlessly over straight vintage denim.",
                swatches: ["#EFE8DD", "#3E6FE3", "#C48A69"],
                pieces: [
                    FlatLayPiece(id: "knit", silhouette: .knitSweater, label: "Ribbed Crewneck", colorHex: "#EFE8DD", accentHex: "#6E6862", xRatio: 0.27, yRatio: 0.34, rotationDegrees: -4, scale: 1.0),
                    FlatLayPiece(id: "denim", silhouette: .denim, label: "Straight Denim", colorHex: "#3E6FE3", accentHex: "#EFE8DD", xRatio: 0.73, yRatio: 0.36, rotationDegrees: 4, scale: 1.0),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Cognac Carryall", colorHex: "#C48A69", accentHex: "#1F2436", xRatio: 0.26, yRatio: 0.77, rotationDegrees: 4, scale: 0.94),
                    FlatLayPiece(id: "shoes", silhouette: .sneakers, label: "Suede Trainers", colorHex: "#EFE8DD", accentHex: "#C48A69", xRatio: 0.73, yRatio: 0.79, rotationDegrees: -5, scale: 0.94)
                ]
            )
        } else if key.contains("black") || key.contains("monochrome") {
            return EditorialLookBoard(
                stylistNote: "Monochrome looks richest when you mix crisp poplin, tailored wool trousers, and dark leather.",
                swatches: ["#1F2436", "#6E6862", "#FFFFFF"],
                pieces: [
                    FlatLayPiece(id: "shirt", silhouette: .buttonShirt, label: "Crisp Poplin", colorHex: "#FFFFFF", accentHex: "#EFE8DD", xRatio: 0.26, yRatio: 0.34, rotationDegrees: -4, scale: 1.0),
                    FlatLayPiece(id: "trousers", silhouette: .trousers, label: "Tailored Wool", colorHex: "#1F2436", accentHex: "#6E6862", xRatio: 0.74, yRatio: 0.36, rotationDegrees: 4, scale: 1.0),
                    FlatLayPiece(id: "glasses", silhouette: .sunglasses, label: "Noir Acetate", colorHex: "#1F2436", accentHex: "#FFFFFF", xRatio: 0.50, yRatio: 0.20, rotationDegrees: 4, scale: 0.90),
                    FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Minimal Loafers", colorHex: "#1F2436", accentHex: "#EFE8DD", xRatio: 0.73, yRatio: 0.79, rotationDegrees: -4, scale: 0.92),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Structured Tote", colorHex: "#3D2B24", accentHex: "#EFE8DD", xRatio: 0.26, yRatio: 0.77, rotationDegrees: -5, scale: 0.92)
                ]
            )
        } else if key.contains("denim") || key.contains("vintage") || key.contains("90s") {
            return EditorialLookBoard(
                stylistNote: "Keep the wash authentic and high-rise—balance vintage denim with a boxy white tee and suede trainers.",
                swatches: ["#3E6FE3", "#FFFFFF", "#C48A69"],
                pieces: [
                    FlatLayPiece(id: "tee", silhouette: .tee, label: "Boxy White Tee", colorHex: "#FFFFFF", accentHex: "#1F2436", xRatio: 0.26, yRatio: 0.33, rotationDegrees: -5, scale: 1.0),
                    FlatLayPiece(id: "denim", silhouette: .denim, label: "90s Straight Jean", colorHex: "#3E6FE3", accentHex: "#EFE8DD", xRatio: 0.73, yRatio: 0.36, rotationDegrees: 4, scale: 1.0),
                    FlatLayPiece(id: "shoes", silhouette: .sneakers, label: "Gum-Sole Trainers", colorHex: "#EFE8DD", accentHex: "#C48A69", xRatio: 0.73, yRatio: 0.79, rotationDegrees: -5, scale: 0.94),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Leather Tote", colorHex: "#C48A69", accentHex: "#1F2436", xRatio: 0.26, yRatio: 0.77, rotationDegrees: 5, scale: 0.92),
                    FlatLayPiece(id: "glasses", silhouette: .sunglasses, label: "90s Oval Frames", colorHex: "#3D2B24", accentHex: "#C48A69", xRatio: 0.50, yRatio: 0.20, rotationDegrees: -3, scale: 0.88)
                ]
            )
        } else if key.contains("pastel") || key.contains("blush") || key.contains("clean") {
            return EditorialLookBoard(
                stylistNote: "Soft tonal layering feels airy and intentional—finish with champagne silk and neutral leather.",
                swatches: ["#EED5C8", "#FFFFFF", "#3D2B24"],
                pieces: [
                    FlatLayPiece(id: "shirt", silhouette: .buttonShirt, label: "Poplin Shirt", colorHex: "#FFFFFF", accentHex: "#EFE8DD", xRatio: 0.27, yRatio: 0.34, rotationDegrees: -4, scale: 1.0),
                    FlatLayPiece(id: "skirt", silhouette: .skirt, label: "Silk Bias Skirt", colorHex: "#EED5C8", accentHex: "#6E6862", xRatio: 0.73, yRatio: 0.36, rotationDegrees: 4, scale: 1.0),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Leather Carryall", colorHex: "#C48A69", accentHex: "#FFFFFF", xRatio: 0.26, yRatio: 0.77, rotationDegrees: -5, scale: 0.92),
                    FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Espresso Loafers", colorHex: "#3D2B24", accentHex: "#EFE8DD", xRatio: 0.73, yRatio: 0.79, rotationDegrees: 4, scale: 0.92)
                ]
            )
        } else if key.contains("street") {
            return EditorialLookBoard(
                stylistNote: "Play with boxy proportion up top and relaxed tailored trousers below, grounded by retro suede trainers.",
                swatches: ["#1F2436", "#FFFFFF", "#C48A69"],
                pieces: [
                    FlatLayPiece(id: "tee", silhouette: .tee, label: "Heavyweight Tee", colorHex: "#FFFFFF", accentHex: "#1F2436", xRatio: 0.26, yRatio: 0.34, rotationDegrees: -5, scale: 1.0),
                    FlatLayPiece(id: "trousers", silhouette: .trousers, label: "Wide-Leg Trouser", colorHex: "#1F2436", accentHex: "#EFE8DD", xRatio: 0.74, yRatio: 0.36, rotationDegrees: 4, scale: 1.0),
                    FlatLayPiece(id: "shoes", silhouette: .sneakers, label: "Retro Trainers", colorHex: "#EFE8DD", accentHex: "#C48A69", xRatio: 0.72, yRatio: 0.79, rotationDegrees: -6, scale: 0.94),
                    FlatLayPiece(id: "glasses", silhouette: .sunglasses, label: "Oval Frames", colorHex: "#3D2B24", accentHex: "#1F2436", xRatio: 0.49, yRatio: 0.20, rotationDegrees: 4, scale: 0.88)
                ]
            )
        } else if key.contains("parisian") || key.contains("luxury") || key.contains("cream") || key.contains("camel") {
            return EditorialLookBoard(
                stylistNote: "Effortless Left Bank tailoring: half-tuck crisp ivory shirting under camel linen and polished loafers.",
                swatches: ["#C48A69", "#FBF5EC", "#1F2436"],
                pieces: [
                    FlatLayPiece(id: "blazer", silhouette: .blazer, label: "Camel Linen Coat", colorHex: "#C48A69", accentHex: "#EFE8DD", xRatio: 0.25, yRatio: 0.34, rotationDegrees: -4, scale: 1.0),
                    FlatLayPiece(id: "shirt", silhouette: .buttonShirt, label: "Ivory Poplin", colorHex: "#FFFFFF", accentHex: "#EFE8DD", xRatio: 0.73, yRatio: 0.35, rotationDegrees: 4, scale: 0.98),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Cognac Tote", colorHex: "#C48A69", accentHex: "#FBF5EC", xRatio: 0.26, yRatio: 0.77, rotationDegrees: -5, scale: 0.92),
                    FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Espresso Loafer", colorHex: "#3D2B24", accentHex: "#C48A69", xRatio: 0.73, yRatio: 0.79, rotationDegrees: 5, scale: 0.92),
                    FlatLayPiece(id: "glasses", silhouette: .sunglasses, label: "Tortoise Frames", colorHex: "#3D2B24", accentHex: "#C48A69", xRatio: 0.50, yRatio: 0.20, rotationDegrees: -3, scale: 0.88)
                ]
            )
        } else if key.contains("sage") || key.contains("terracotta") || key.contains("linen") {
            return EditorialLookBoard(
                stylistNote: "Sunlit organic tones shine in breathable linen—echo terracotta leather in your everyday tote.",
                swatches: ["#4EA374", "#E0533C", "#FBF5EC"],
                pieces: [
                    FlatLayPiece(id: "shirt", silhouette: .buttonShirt, label: "Linen Button-Down", colorHex: "#FFFFFF", accentHex: "#FBF5EC", xRatio: 0.26, yRatio: 0.34, rotationDegrees: -4, scale: 1.0),
                    FlatLayPiece(id: "skirt", silhouette: .skirt, label: "Satin Midi Skirt", colorHex: "#EED5C8", accentHex: "#6E6862", xRatio: 0.73, yRatio: 0.36, rotationDegrees: 4, scale: 1.0),
                    FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Terracotta Tote", colorHex: "#C48A69", accentHex: "#FBF5EC", xRatio: 0.26, yRatio: 0.77, rotationDegrees: -4, scale: 0.92),
                    FlatLayPiece(id: "shoes", silhouette: .sneakers, label: "Cream Trainers", colorHex: "#EFE8DD", accentHex: "#C48A69", xRatio: 0.73, yRatio: 0.79, rotationDegrees: 5, scale: 0.92)
                ]
            )
        }

        // Dynamic editorial collage for custom user-added options
        let palette = ["#C48A69", "#3E6FE3", "#4EA374", "#1F2436", "#EED5C8"]
        let seed = abs(option.title.unicodeScalars.reduce(0) { ($0 &* 31) &+ Int($1.value) })
        let topHex = palette[seed % palette.count]
        let bottomHex = category == .colorPalette ? palette[(seed + 1) % palette.count] : "#1F2436"
        let accentHex = palette[(seed + 2) % palette.count]

        return EditorialLookBoard(
            stylistNote: "Anchor your silhouette around \(option.title), balancing structure with crisp studio staples.",
            swatches: [topHex, bottomHex, accentHex],
            pieces: [
                FlatLayPiece(id: "top", silhouette: .blazer, label: option.title, colorHex: topHex, accentHex: "#FFFFFF", xRatio: 0.26, yRatio: 0.34, rotationDegrees: -4, scale: 1.0),
                FlatLayPiece(id: "bottom", silhouette: .trousers, label: "Tailored Bottom", colorHex: bottomHex, accentHex: "#EFE8DD", xRatio: 0.74, yRatio: 0.36, rotationDegrees: 4, scale: 1.0),
                FlatLayPiece(id: "bag", silhouette: .toteBag, label: "Everyday Tote", colorHex: accentHex, accentHex: "#FFFFFF", xRatio: 0.26, yRatio: 0.77, rotationDegrees: -5, scale: 0.92),
                FlatLayPiece(id: "shoes", silhouette: .loafers, label: "Editorial Loafers", colorHex: "#3D2B24", accentHex: "#EFE8DD", xRatio: 0.73, yRatio: 0.79, rotationDegrees: 5, scale: 0.92)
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

/// Warm Linen & Couture Atelier Dial theme tokens.
enum StyleTheme {
    /// Warm Linen main screen background (#FBF5EC)
    static let background = Color(hex: "#FBF5EC")
    /// Crisp White elevated card & container surface (#FFFFFF)
    static let cardBackground = Color(hex: "#FFFFFF")
    /// Warm Sand segmented pill & input container surface (#EFE8DD)
    static let subtleSurface = Color(hex: "#EFE8DD")
    /// Soft Linen-Sand tag background (#F3EFE8)
    static let tagBackground = Color(hex: "#F3EFE8")
    /// Warm subtle hairline border (#E5DDD0)
    static let border = Color(hex: "#E5DDD0")
    /// Deep Ink Navy primary text, active pill & active checkmarks (#1F2436)
    static let primaryText = Color(hex: "#1F2436")
    /// Warm Slate secondary text & subtitles (#6E6862)
    static let secondaryText = Color(hex: "#6E6862")
    /// Warm Terracotta Red accent & top needle pointer fill (#E0533C)
    static let accentTerracotta = Color(hex: "#E0533C")
    /// Fresh Pistachio Green add (+) action button fill (#4EA374)
    static let addButtonGreen = Color(hex: "#4EA374")

    /// Wheel slice fill and contrasting label text pair.
    struct SliceAppearance {
        let fill: Color
        let text: Color
    }

    /// Couture Atelier Dial palette: serene tonal ivory, parchment, sand, and stone segments.
    static let atelierPalette: [SliceAppearance] = [
        SliceAppearance(fill: Color(hex: "#FFFFFF"), text: primaryText),
        SliceAppearance(fill: Color(hex: "#F3ECE1"), text: primaryText),
        SliceAppearance(fill: Color(hex: "#EAE0D0"), text: primaryText),
        SliceAppearance(fill: Color(hex: "#F8F3EA"), text: primaryText),
        SliceAppearance(fill: Color(hex: "#EDE5D8"), text: primaryText),
        SliceAppearance(fill: Color(hex: "#E4EAE4"), text: primaryText)
    ]

    /// Editorial swatch palette used for Customize Options dot accents.
    static let slicePalette: [SliceAppearance] = [
        SliceAppearance(fill: Color(hex: "#E0533C"), text: Color(hex: "#FFFFFF")),
        SliceAppearance(fill: Color(hex: "#1F2436"), text: Color(hex: "#FFFFFF")),
        SliceAppearance(fill: Color(hex: "#C48A69"), text: Color(hex: "#FFFFFF")),
        SliceAppearance(fill: Color(hex: "#4EA374"), text: Color(hex: "#FFFFFF")),
        SliceAppearance(fill: Color(hex: "#8E7B70"), text: Color(hex: "#FFFFFF")),
        SliceAppearance(fill: Color(hex: "#3E6FE3"), text: Color(hex: "#FFFFFF"))
    ]

    /// Returns a subtle luxury dial slice color while avoiding adjacent duplicates.
    static func atelierSliceAppearance(
        at index: Int,
        totalCount: Int,
        isHighlighted: Bool = false
    ) -> SliceAppearance {
        if isHighlighted {
            return SliceAppearance(
                fill: Color(hex: "#FBE9E3"),
                text: accentTerracotta
            )
        }
        let paletteCount = atelierPalette.count
        var colorIndex = index % paletteCount
        if totalCount > 1 && index == totalCount - 1 && colorIndex == 0 {
            colorIndex = 1
        }
        return atelierPalette[colorIndex]
    }

    /// Returns an editorial swatch color for list dot indicators.
    static func sliceAppearance(at index: Int, totalCount: Int) -> SliceAppearance {
        let paletteCount = slicePalette.count
        var colorIndex = index % paletteCount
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
