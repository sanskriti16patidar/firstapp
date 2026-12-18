//
//  StyleModels.swift
//  StyleSpinner
//
//  Data models, Warm Linen editorial theme & Atelier Dial palette, expanded curated
//  presets (38 styles across 3 categories), and modular 20-piece studio flat-lay engine.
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

// MARK: - Studio Flat-Lay Collage Models (20 Cutout Pieces)

/// Studio garment cutout assets bundled in Assets.xcassets.
enum GarmentSilhouette: String, Codable, CaseIterable {
    case blazer
    case trenchCoat
    case leatherJacket
    case knitSweater
    case cardigan
    case buttonShirt
    case tee
    case slipDress
    case trousers
    case denim
    case cargoTrousers
    case skirt
    case loafers
    case sneakers
    case ankleBoots
    case balletFlats
    case toteBag
    case crossbodyBag
    case sunglasses
    case silkScarf

    /// Asset catalog image name for crisp transparent flat-lay photography.
    var assetName: String {
        switch self {
        case .blazer:
            return "garment_blazer"
        case .trenchCoat:
            return "garment_trench"
        case .leatherJacket:
            return "garment_leather_jacket"
        case .knitSweater:
            return "garment_knit"
        case .cardigan:
            return "garment_cardigan"
        case .buttonShirt:
            return "garment_shirt"
        case .tee:
            return "garment_tee"
        case .slipDress:
            return "garment_slip_dress"
        case .trousers:
            return "garment_trousers"
        case .denim:
            return "garment_denim"
        case .cargoTrousers:
            return "garment_cargo"
        case .skirt:
            return "garment_skirt"
        case .loafers:
            return "garment_loafers"
        case .sneakers:
            return "garment_sneakers"
        case .ankleBoots:
            return "garment_boots"
        case .balletFlats:
            return "garment_flats"
        case .toteBag:
            return "garment_tote"
        case .crossbodyBag:
            return "garment_crossbody"
        case .sunglasses:
            return "garment_sunglasses"
        case .silkScarf:
            return "garment_scarf"
        }
    }

    /// Editorial display dimensions tuned to prevent label collisions on the collage board.
    var frameSize: CGSize {
        switch self {
        case .blazer:
            return CGSize(width: 84, height: 94)
        case .trenchCoat:
            return CGSize(width: 86, height: 102)
        case .leatherJacket:
            return CGSize(width: 86, height: 90)
        case .knitSweater:
            return CGSize(width: 86, height: 88)
        case .cardigan:
            return CGSize(width: 86, height: 78)
        case .buttonShirt:
            return CGSize(width: 80, height: 94)
        case .tee:
            return CGSize(width: 82, height: 72)
        case .slipDress:
            return CGSize(width: 64, height: 112)
        case .trousers:
            return CGSize(width: 66, height: 98)
        case .denim:
            return CGSize(width: 58, height: 98)
        case .cargoTrousers:
            return CGSize(width: 64, height: 98)
        case .skirt:
            return CGSize(width: 72, height: 94)
        case .loafers:
            return CGSize(width: 56, height: 70)
        case .sneakers:
            return CGSize(width: 62, height: 72)
        case .ankleBoots:
            return CGSize(width: 58, height: 76)
        case .balletFlats:
            return CGSize(width: 56, height: 72)
        case .toteBag:
            return CGSize(width: 60, height: 74)
        case .crossbodyBag:
            return CGSize(width: 64, height: 72)
        case .sunglasses:
            return CGSize(width: 50, height: 46)
        case .silkScarf:
            return CGSize(width: 56, height: 56)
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

// MARK: - Modular Wardrobe Styling Engine

private struct WardrobeGarmentSpec {
    let silhouette: GarmentSilhouette
    let label: String
    let hex: String
}

private struct WardrobeLookFormula {
    let tops: [WardrobeGarmentSpec]
    let bottoms: [WardrobeGarmentSpec]
    let shoes: [WardrobeGarmentSpec]
    let bags: [WardrobeGarmentSpec]
    let accents: [WardrobeGarmentSpec?]
    let swatches: [String]
    let notes: [String]
    let isCustomFallback: Bool

    init(
        tops: [WardrobeGarmentSpec],
        bottoms: [WardrobeGarmentSpec],
        shoes: [WardrobeGarmentSpec],
        bags: [WardrobeGarmentSpec],
        accents: [WardrobeGarmentSpec?] = [nil],
        swatches: [String],
        notes: [String],
        isCustomFallback: Bool = false
    ) {
        self.tops = tops
        self.bottoms = bottoms
        self.shoes = shoes
        self.bags = bags
        self.accents = accents.isEmpty ? [nil] : accents
        self.swatches = swatches
        self.notes = notes
        self.isCustomFallback = isCustomFallback
    }
}

/// Complete editorial board configuration: flat-lay pieces, swatch palette, and stylist note.
struct EditorialLookBoard: Equatable {
    let stylistNote: String
    let swatches: [String]
    let pieces: [FlatLayPiece]

    static func board(
        for option: StyleOption,
        category: StyleCategory,
        variation: Int = 0
    ) -> EditorialLookBoard {
        let formula = resolveFormula(for: option, category: category)
        let seed = stableHash(option.title)
        let v = abs(variation)

        let topIndex = (v == 0 && !formula.isCustomFallback) ? 0 : (seed + v) % formula.tops.count
        let bottomIndex = (v == 0 && !formula.isCustomFallback) ? 0 : (seed + v * 2 + 1) % formula.bottoms.count
        let top = formula.tops[topIndex]
        let bottom = formula.bottoms[bottomIndex]
        let shoe = formula.shoes[(seed + v) % formula.shoes.count]
        let bag = formula.bags[(seed + v + 1) % formula.bags.count]
        let accentIndex = (v == 0 && !formula.isCustomFallback) ? 0 : (seed + v) % formula.accents.count
        let accent = formula.accents[accentIndex]
        let note = formula.notes[(seed + v) % formula.notes.count]

        let pieces = composeLayout(
            top: top,
            bottom: bottom,
            shoe: shoe,
            bag: bag,
            accent: accent,
            layoutVariant: (seed + v) % 3
        )

        return EditorialLookBoard(
            stylistNote: note,
            swatches: formula.swatches,
            pieces: pieces
        )
    }

    private static func composeLayout(
        top: WardrobeGarmentSpec,
        bottom: WardrobeGarmentSpec,
        shoe: WardrobeGarmentSpec,
        bag: WardrobeGarmentSpec,
        accent: WardrobeGarmentSpec?,
        layoutVariant: Int
    ) -> [FlatLayPiece] {
        let hasAccent = accent != nil
        let bottomY: Double = hasAccent ? 0.79 : 0.77
        let topScale: Double = hasAccent ? 1.0 : 1.02
        let bottomScale: Double = hasAccent ? 0.92 : 0.95

        var pieces: [FlatLayPiece]

        // One-piece silhouette (silk slip dress) uses an airy column + outerwear arrangement
        if bottom.silhouette == .slipDress || top.silhouette == .slipDress {
            let dress = top.silhouette == .slipDress ? top : bottom
            let outer = top.silhouette == .slipDress ? bottom : top

            pieces = [
                FlatLayPiece(id: "outer-\(outer.silhouette.rawValue)", silhouette: outer.silhouette, label: outer.label, colorHex: outer.hex, accentHex: "#EFE8DD", xRatio: 0.27, yRatio: 0.37, rotationDegrees: -4, scale: topScale),
                FlatLayPiece(id: "dress-\(dress.silhouette.rawValue)", silhouette: dress.silhouette, label: dress.label, colorHex: dress.hex, accentHex: "#EFE8DD", xRatio: 0.73, yRatio: 0.37, rotationDegrees: 4, scale: 0.97),
                FlatLayPiece(id: "bag-\(bag.silhouette.rawValue)", silhouette: bag.silhouette, label: bag.label, colorHex: bag.hex, accentHex: "#FFFFFF", xRatio: 0.27, yRatio: 0.78, rotationDegrees: -5, scale: bottomScale),
                FlatLayPiece(id: "shoe-\(shoe.silhouette.rawValue)", silhouette: shoe.silhouette, label: shoe.label, colorHex: shoe.hex, accentHex: "#EFE8DD", xRatio: 0.73, yRatio: 0.81, rotationDegrees: 5, scale: bottomScale)
            ]
        } else {
            switch layoutVariant {
            case 0:
                // Classic left-top / right-bottom Indyx grid
                pieces = [
                    FlatLayPiece(id: "top-\(top.silhouette.rawValue)", silhouette: top.silhouette, label: top.label, colorHex: top.hex, accentHex: "#EFE8DD", xRatio: 0.27, yRatio: 0.36, rotationDegrees: -4, scale: topScale),
                    FlatLayPiece(id: "bottom-\(bottom.silhouette.rawValue)", silhouette: bottom.silhouette, label: bottom.label, colorHex: bottom.hex, accentHex: "#6E6862", xRatio: 0.73, yRatio: 0.38, rotationDegrees: 4, scale: topScale),
                    FlatLayPiece(id: "bag-\(bag.silhouette.rawValue)", silhouette: bag.silhouette, label: bag.label, colorHex: bag.hex, accentHex: "#FFFFFF", xRatio: 0.26, yRatio: bottomY, rotationDegrees: -5, scale: bottomScale),
                    FlatLayPiece(id: "shoe-\(shoe.silhouette.rawValue)", silhouette: shoe.silhouette, label: shoe.label, colorHex: shoe.hex, accentHex: "#EFE8DD", xRatio: 0.73, yRatio: bottomY + 0.01, rotationDegrees: 5, scale: bottomScale)
                ]
            case 1:
                // Mirrored editorial spread: bottom on left, top on right
                pieces = [
                    FlatLayPiece(id: "bottom-\(bottom.silhouette.rawValue)", silhouette: bottom.silhouette, label: bottom.label, colorHex: bottom.hex, accentHex: "#6E6862", xRatio: 0.27, yRatio: 0.37, rotationDegrees: -4, scale: topScale),
                    FlatLayPiece(id: "top-\(top.silhouette.rawValue)", silhouette: top.silhouette, label: top.label, colorHex: top.hex, accentHex: "#EFE8DD", xRatio: 0.73, yRatio: 0.36, rotationDegrees: 4, scale: topScale),
                    FlatLayPiece(id: "shoe-\(shoe.silhouette.rawValue)", silhouette: shoe.silhouette, label: shoe.label, colorHex: shoe.hex, accentHex: "#EFE8DD", xRatio: 0.26, yRatio: bottomY, rotationDegrees: -5, scale: bottomScale),
                    FlatLayPiece(id: "bag-\(bag.silhouette.rawValue)", silhouette: bag.silhouette, label: bag.label, colorHex: bag.hex, accentHex: "#FFFFFF", xRatio: 0.73, yRatio: bottomY, rotationDegrees: 5, scale: bottomScale)
                ]
            default:
                // Diagonal studio flat-lay
                pieces = [
                    FlatLayPiece(id: "top-\(top.silhouette.rawValue)", silhouette: top.silhouette, label: top.label, colorHex: top.hex, accentHex: "#EFE8DD", xRatio: 0.28, yRatio: 0.36, rotationDegrees: -5, scale: topScale),
                    FlatLayPiece(id: "bottom-\(bottom.silhouette.rawValue)", silhouette: bottom.silhouette, label: bottom.label, colorHex: bottom.hex, accentHex: "#6E6862", xRatio: 0.72, yRatio: 0.39, rotationDegrees: 4, scale: topScale),
                    FlatLayPiece(id: "bag-\(bag.silhouette.rawValue)", silhouette: bag.silhouette, label: bag.label, colorHex: bag.hex, accentHex: "#FFFFFF", xRatio: 0.26, yRatio: bottomY, rotationDegrees: 4, scale: bottomScale),
                    FlatLayPiece(id: "shoe-\(shoe.silhouette.rawValue)", silhouette: shoe.silhouette, label: shoe.label, colorHex: shoe.hex, accentHex: "#EFE8DD", xRatio: 0.73, yRatio: bottomY + 0.01, rotationDegrees: -5, scale: bottomScale)
                ]
            }
        }

        if let accent {
            pieces.append(
                FlatLayPiece(
                    id: "accent-\(accent.silhouette.rawValue)",
                    silhouette: accent.silhouette,
                    label: accent.label,
                    colorHex: accent.hex,
                    accentHex: "#C48A69",
                    xRatio: 0.50,
                    yRatio: layoutVariant == 1 ? 0.58 : 0.57,
                    rotationDegrees: layoutVariant == 1 ? 5 : -4,
                    scale: 0.88
                )
            )
        }

        return pieces
    }

    private static func resolveFormula(for option: StyleOption, category: StyleCategory) -> WardrobeLookFormula {
        let key = option.title.lowercased()

        // Outerwear & Parisian Trench silhouettes (intentional silk scarf option, no cluttered glasses)
        if key.contains("trench") || key.contains("parisian") || key.contains("espresso atelier") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .trenchCoat, label: "Stone Trench Coat", hex: "#D6C5AD"),
                    WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Ivory Poplin", hex: "#FFFFFF"),
                    WardrobeGarmentSpec(silhouette: .blazer, label: "Camel Linen Blazer", hex: "#C48A69")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .denim, label: "Straight Denim", hex: "#3E6FE3"),
                    WardrobeGarmentSpec(silhouette: .trousers, label: "Pleated Trousers", hex: "#1F2436")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .balletFlats, label: "Oxblood Mary Janes", hex: "#6B2D38"),
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Espresso Loafers", hex: "#3D2B24")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Crescent Bag", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Tote", hex: "#C48A69")
                ],
                accents: [
                    WardrobeGarmentSpec(silhouette: .silkScarf, label: "Printed Silk Scarf", hex: "#E0533C"),
                    nil
                ],
                swatches: ["#D6C5AD", "#1F2436", "#6B2D38"],
                notes: [
                    "Cinch a stone trench over crisp ivory shirting, then finish with oxblood flats and a silk neck scarf.",
                    "Left Bank formula: half-tucked poplin, straight-leg denim, and polished leather grounded in warm neutrals."
                ]
            )
        }

        // Leather Moto / Downtown Edge (sleek dark sunglasses fit, no scarf)
        if key.contains("moto") || key.contains("leather") || key.contains("downtown") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .leatherJacket, label: "Leather Moto Jacket", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .tee, label: "Boxy White Tee", hex: "#FFFFFF")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .denim, label: "90s Straight Denim", hex: "#3E6FE3"),
                    WardrobeGarmentSpec(silhouette: .skirt, label: "Bias Silk Midi", hex: "#EED5C8"),
                    WardrobeGarmentSpec(silhouette: .trousers, label: "Wide-Leg Wool", hex: "#1F2436")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .ankleBoots, label: "Chelsea Ankle Boots", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .sneakers, label: "Retro Trainers", hex: "#EFE8DD")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Crescent Shoulder", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Leather Tote", hex: "#C48A69")
                ],
                accents: [
                    WardrobeGarmentSpec(silhouette: .sunglasses, label: "Noir Oval Frames", hex: "#1F2436"),
                    nil
                ],
                swatches: ["#1F2436", "#FFFFFF", "#3E6FE3"],
                notes: [
                    "Contrast structured calfskin leather against fluid silk or vintage denim, anchored by sleek Chelsea boots.",
                    "Keep the layering sharp: a cropped moto jacket over a heavyweight tee and dark leather accessories."
                ]
            )
        }

        // Evening / Silk Slip Dress / Romantic Burgundy (clean 4-piece silhouette—no daytime glasses or scarf clutter)
        if key.contains("slip") || key.contains("evening") || key.contains("burgundy") || key.contains("blush") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .blazer, label: "Linen Blazer", hex: "#C48A69"),
                    WardrobeGarmentSpec(silhouette: .cardigan, label: "Sage Knit Cardigan", hex: "#9CAF96"),
                    WardrobeGarmentSpec(silhouette: .leatherJacket, label: "Cropped Moto", hex: "#1F2436")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .slipDress, label: "Espresso Silk Slip", hex: "#4A322B"),
                    WardrobeGarmentSpec(silhouette: .skirt, label: "Champagne Satin", hex: "#EED5C8")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .balletFlats, label: "Oxblood Mary Janes", hex: "#6B2D38"),
                    WardrobeGarmentSpec(silhouette: .ankleBoots, label: "Sleek Ankle Boots", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Espresso Loafers", hex: "#3D2B24")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Pebble Crescent Bag", hex: "#1F2436")
                ],
                accents: [nil],
                swatches: ["#4A322B", "#6B2D38", "#EED5C8"],
                notes: [
                    "Draped espresso silk feels effortless after dusk—layer a tailored blazer over the shoulders and add oxblood flats.",
                    "Pair bias-cut satin sheen with matte leather and clean tailoring for understated evening polish."
                ]
            )
        }

        // Cozy Knit / Cardigan / Sage / Soft Pastel (clean 4-piece cozy textures—no scarf/glasses clutter)
        if key.contains("knit") || key.contains("cardigan") || key.contains("sage") || key.contains("pastel") || key.contains("creative") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .cardigan, label: "Sage Ribbed Cardigan", hex: "#9CAF96"),
                    WardrobeGarmentSpec(silhouette: .knitSweater, label: "Cream Ribbed Knit", hex: "#EFE8DD"),
                    WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Ivory Poplin", hex: "#FFFFFF")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .skirt, label: "Champagne Midi", hex: "#EED5C8"),
                    WardrobeGarmentSpec(silhouette: .denim, label: "Vintage Straight Jean", hex: "#3E6FE3"),
                    WardrobeGarmentSpec(silhouette: .cargoTrousers, label: "Olive Utility Pant", hex: "#6F7354")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .balletFlats, label: "Burgundy Flats", hex: "#6B2D38"),
                    WardrobeGarmentSpec(silhouette: .sneakers, label: "Cream Gum Trainers", hex: "#EFE8DD"),
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Espresso Loafers", hex: "#3D2B24")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Carryall", hex: "#C48A69"),
                    WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Crescent Bag", hex: "#1F2436")
                ],
                accents: [nil],
                swatches: ["#9CAF96", "#EFE8DD", "#C48A69"],
                notes: [
                    "Mix lofty ribbed wool knitwear against fluid satin or relaxed denim for warm, tactile dimension.",
                    "Soft sage and ivory tones come alive when anchored by cognac leather and crisp tonal footwear."
                ]
            )
        }

        // Utility / Streetwear / Olive / Athleisure / Cargo (clean 4-piece streetwear—occasional shades on Restyle, never scarf)
        if key.contains("street") || key.contains("cargo") || key.contains("olive") || key.contains("athleisure") || key.contains("studio") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .tee, label: "Heavyweight Boxy Tee", hex: "#FFFFFF"),
                    WardrobeGarmentSpec(silhouette: .leatherJacket, label: "Cropped Leather Jacket", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .knitSweater, label: "Relaxed Crewneck", hex: "#EFE8DD")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .cargoTrousers, label: "Olive Utility Pant", hex: "#6F7354"),
                    WardrobeGarmentSpec(silhouette: .trousers, label: "Wide-Leg Trouser", hex: "#1F2436")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .sneakers, label: "Suede Retro Trainers", hex: "#EFE8DD"),
                    WardrobeGarmentSpec(silhouette: .ankleBoots, label: "Lug Chelsea Boots", hex: "#1F2436")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Crescent Crossbody", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .toteBag, label: "Everyday Tote", hex: "#C48A69")
                ],
                accents: [
                    nil,
                    WardrobeGarmentSpec(silhouette: .sunglasses, label: "90s Oval Shades", hex: "#3D2B24")
                ],
                swatches: ["#6F7354", "#1F2436", "#EFE8DD"],
                notes: [
                    "Balance relaxed olive utility trousers with a crisp boxy tee and retro suede trainers.",
                    "Play with utilitarian volume below and structured outerwear up top—keep accessories minimal."
                ]
            )
        }

        // Prep School / Casual Chic / Quiet Luxury / Ivory & Camel (tailored 4-piece edit)
        if key.contains("casual") || key.contains("prep") || key.contains("luxury") || key.contains("camel") || key.contains("cream") || key.contains("oatmeal") || key.contains("sand") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .blazer, label: "Camel Linen Blazer", hex: "#C48A69"),
                    WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Crisp Poplin Shirt", hex: "#FFFFFF"),
                    WardrobeGarmentSpec(silhouette: .trenchCoat, label: "Stone Trench Coat", hex: "#D6C5AD")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .trousers, label: "Pleated Trousers", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .denim, label: "Straight Wash Denim", hex: "#3E6FE3"),
                    WardrobeGarmentSpec(silhouette: .skirt, label: "Bias Silk Midi", hex: "#EED5C8")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Penny Loafers", hex: "#3D2B24"),
                    WardrobeGarmentSpec(silhouette: .balletFlats, label: "Mary Jane Flats", hex: "#6B2D38")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Leather Tote", hex: "#C48A69"),
                    WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Crescent Bag", hex: "#1F2436")
                ],
                accents: [nil],
                swatches: ["#C48A69", "#FBF5EC", "#1F2436"],
                notes: [
                    "Pair relaxed camel tailoring with crisp shirting and espresso leather loafers for effortless polish.",
                    "Let quiet luxury speak through clean 4-piece tailoring and warm caramel leather."
                ]
            )
        }

        // Riviera Scarf Edit specifically highlights the silk scarf
        if key.contains("scarf") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Linen Button-Down", hex: "#FFFFFF"),
                    WardrobeGarmentSpec(silhouette: .knitSweater, label: "Ivory Fine Knit", hex: "#EFE8DD")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .denim, label: "90s Straight Jeans", hex: "#3E6FE3"),
                    WardrobeGarmentSpec(silhouette: .skirt, label: "Silk Midi Skirt", hex: "#EED5C8")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Penny Loafers", hex: "#3D2B24"),
                    WardrobeGarmentSpec(silhouette: .balletFlats, label: "Oxblood Flats", hex: "#6B2D38")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Leather Tote", hex: "#C48A69")
                ],
                accents: [
                    WardrobeGarmentSpec(silhouette: .silkScarf, label: "Printed Silk Scarf", hex: "#E0533C")
                ],
                swatches: ["#E0533C", "#FFFFFF", "#C48A69"],
                notes: [
                    "Knot a terracotta silk square loosely around open poplin or at the handle of a cognac tote.",
                    "Sunlit Riviera tailoring keeps proportions relaxed so the printed silk scarf anchors the palette."
                ]
            )
        }

        // Vintage Denim / 90s / Off-Duty Model / Coastal Linen / Riviera / Butter (sunny sunglasses fit naturally)
        if key.contains("denim") || key.contains("90s") || key.contains("vintage") || key.contains("model") || key.contains("riviera") || key.contains("coastal") || key.contains("butter") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Linen Button-Down", hex: "#FFFFFF"),
                    WardrobeGarmentSpec(silhouette: .tee, label: "Heavyweight Tee", hex: "#FFFFFF"),
                    WardrobeGarmentSpec(silhouette: .blazer, label: "Relaxed Blazer", hex: "#C48A69")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .denim, label: "90s Straight Jeans", hex: "#3E6FE3"),
                    WardrobeGarmentSpec(silhouette: .skirt, label: "Silk Midi Skirt", hex: "#EED5C8")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .sneakers, label: "Gum-Sole Trainers", hex: "#EFE8DD"),
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Penny Loafers", hex: "#3D2B24"),
                    WardrobeGarmentSpec(silhouette: .balletFlats, label: "Oxblood Flats", hex: "#6B2D38")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .toteBag, label: "Leather Carryall", hex: "#C48A69"),
                    WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Black Crescent Bag", hex: "#1F2436")
                ],
                accents: [
                    WardrobeGarmentSpec(silhouette: .sunglasses, label: "90s Oval Frames", hex: "#3D2B24"),
                    nil
                ],
                swatches: ["#3E6FE3", "#FFFFFF", "#C48A69"],
                notes: [
                    "Keep the denim wash vintage and high-waisted, then loosen up crisp shirting with rolled sleeves.",
                    "Off-duty ease: pair straight-leg denim and a boxy tee with structured leather and sunlit shades."
                ]
            )
        }

        // Minimalist Black / Monochrome / Slate / Gallery Minimal (strictly uncluttered 4-piece gallery edit)
        if key.contains("black") || key.contains("monochrome") || key.contains("slate") || key.contains("minimal") || key.contains("clean") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Architectural Poplin", hex: "#FFFFFF"),
                    WardrobeGarmentSpec(silhouette: .leatherJacket, label: "Leather Moto Jacket", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .blazer, label: "Structured Blazer", hex: "#C48A69")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .trousers, label: "Pleated Wool Pant", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .slipDress, label: "Bias Silk Slip", hex: "#4A322B")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .ankleBoots, label: "Polished Ankle Boots", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Minimal Loafers", hex: "#3D2B24")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Sculpted Crescent", hex: "#1F2436")
                ],
                accents: [nil],
                swatches: ["#1F2436", "#6E6862", "#FFFFFF"],
                notes: [
                    "Monochrome feels richest through texture contrast: crisp poplin, tailored wool, and polished calfskin.",
                    "Strip away visual noise—let sharp trouser pleats and sculptural black leather carry the silhouette."
                ]
            )
        }

        // Berry & Poplin Edit (Fair Cool / Deep Rich crisp contrast)
        if key.contains("berry") || key.contains("poplin") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Crisp White Poplin", hex: "#FFFFFF"),
                    WardrobeGarmentSpec(silhouette: .blazer, label: "Structured Blazer", hex: "#C48A69")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .trousers, label: "Pleated Navy Trouser", hex: "#1F2436"),
                    WardrobeGarmentSpec(silhouette: .skirt, label: "Fluid Midi Skirt", hex: "#EED5C8")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .balletFlats, label: "Oxblood Mary Janes", hex: "#6B2D38"),
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Polished Loafers", hex: "#3D2B24")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Black Crescent Bag", hex: "#1F2436")
                ],
                accents: [nil],
                swatches: ["#FFFFFF", "#6B2D38", "#1F2436"],
                notes: [
                    "Optic white poplin near the face illuminates cool and deep complexions, balanced by rich oxblood flats.",
                    "Keep tailoring sharp and contrast clean—deep navy trousers and berry leather anchor the palette."
                ]
            )
        }

        // Ivory & Sage Layer (Light Warm / Medium Olive gentle harmony)
        if key.contains("ivory") && key.contains("sage") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .cardigan, label: "Sage Ribbed Cardigan", hex: "#9CAF96"),
                    WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Warm Ivory Poplin", hex: "#FBF5EC")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .skirt, label: "Champagne Satin Midi", hex: "#EED5C8"),
                    WardrobeGarmentSpec(silhouette: .denim, label: "Straight Wash Denim", hex: "#3E6FE3")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Espresso Loafers", hex: "#3D2B24"),
                    WardrobeGarmentSpec(silhouette: .sneakers, label: "Cream Gum Trainers", hex: "#EFE8DD")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Leather Tote", hex: "#C48A69")
                ],
                accents: [nil],
                swatches: ["#9CAF96", "#FBF5EC", "#C48A69"],
                notes: [
                    "Soft sage knitwear and warm champagne satin flatter golden and olive undertones without harsh contrast.",
                    "Finish with cognac leather and espresso loafers to echo warm undertones effortlessly."
                ]
            )
        }

        // Terracotta & Cream (Tan Warm / Light Warm sunlit glow)
        if key.contains("terracotta") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .blazer, label: "Camel Linen Blazer", hex: "#C48A69"),
                    WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Warm Linen Shirt", hex: "#FBF5EC")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .skirt, label: "Champagne Midi", hex: "#EED5C8"),
                    WardrobeGarmentSpec(silhouette: .denim, label: "Vintage Straight Jean", hex: "#3E6FE3")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Penny Loafers", hex: "#3D2B24"),
                    WardrobeGarmentSpec(silhouette: .sneakers, label: "Retro Gum Trainers", hex: "#EFE8DD")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Carryall", hex: "#C48A69")
                ],
                accents: [
                    WardrobeGarmentSpec(silhouette: .silkScarf, label: "Terracotta Silk Scarf", hex: "#E0533C"),
                    nil
                ],
                swatches: ["#E0533C", "#FBF5EC", "#C48A69"],
                notes: [
                    "Knot a sunlit terracotta scarf beside warm cream shirting to make golden and bronze skin tones glow.",
                    "Camel tailoring and warm rust tones bring instant warmth with zero effort."
                ]
            )
        }

        // Olive & Espresso (Medium Olive / Tan Golden earthy polish)
        if key.contains("olive") && key.contains("espresso") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .blazer, label: "Camel Linen Blazer", hex: "#C48A69"),
                    WardrobeGarmentSpec(silhouette: .knitSweater, label: "Oatmeal Ribbed Knit", hex: "#EFE8DD")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .cargoTrousers, label: "Olive Utility Pant", hex: "#6F7354"),
                    WardrobeGarmentSpec(silhouette: .slipDress, label: "Espresso Silk Slip", hex: "#4A322B")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .loafers, label: "Espresso Loafers", hex: "#3D2B24"),
                    WardrobeGarmentSpec(silhouette: .ankleBoots, label: "Chelsea Boots", hex: "#1F2436")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Leather Tote", hex: "#C48A69")
                ],
                accents: [nil],
                swatches: ["#6F7354", "#4A322B", "#C48A69"],
                notes: [
                    "Muted olive and deep espresso harmonize seamlessly with olive and toasted almond skin tones.",
                    "Layer warm camel linen over earthy olive tailoring for grounded everyday polish."
                ]
            )
        }

        // Cobalt & Crisp White (Deep Rich / Fair Cool radiant high-contrast)
        if key.contains("cobalt") && key.contains("white") {
            return WardrobeLookFormula(
                tops: [
                    WardrobeGarmentSpec(silhouette: .tee, label: "Crisp Boxy White Tee", hex: "#FFFFFF"),
                    WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Optic White Poplin", hex: "#FFFFFF")
                ],
                bottoms: [
                    WardrobeGarmentSpec(silhouette: .denim, label: "Cobalt Straight Denim", hex: "#3E6FE3"),
                    WardrobeGarmentSpec(silhouette: .trousers, label: "Pleated Navy Pant", hex: "#1F2436")
                ],
                shoes: [
                    WardrobeGarmentSpec(silhouette: .sneakers, label: "Clean Gum Trainers", hex: "#EFE8DD"),
                    WardrobeGarmentSpec(silhouette: .ankleBoots, label: "Sleek Ankle Boots", hex: "#1F2436")
                ],
                bags: [
                    WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Sculpted Crescent", hex: "#1F2436")
                ],
                accents: [
                    WardrobeGarmentSpec(silhouette: .sunglasses, label: "90s Oval Frames", hex: "#1F2436"),
                    nil
                ],
                swatches: ["#3E6FE3", "#FFFFFF", "#1F2436"],
                notes: [
                    "Bright optic white paired with rich cobalt denim delivers radiant clarity on deep and cool skin tones.",
                    "Crisp high-contrast basics stay effortless with clean retro trainers and sculptural black leather."
                ]
            )
        }

        // Warm Editorial / Custom User Options
        return customLookFormula(for: option, category: category)
    }

    private static func customLookFormula(for option: StyleOption, category: StyleCategory) -> WardrobeLookFormula {
        let allTops: [WardrobeGarmentSpec] = [
            WardrobeGarmentSpec(silhouette: .blazer, label: "Camel Linen Blazer", hex: "#C48A69"),
            WardrobeGarmentSpec(silhouette: .trenchCoat, label: "Stone Trench Coat", hex: "#D6C5AD"),
            WardrobeGarmentSpec(silhouette: .cardigan, label: "Sage Cardigan", hex: "#9CAF96"),
            WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Ivory Poplin", hex: "#FFFFFF"),
            WardrobeGarmentSpec(silhouette: .leatherJacket, label: "Leather Jacket", hex: "#1F2436"),
            WardrobeGarmentSpec(silhouette: .knitSweater, label: "Ribbed Knit", hex: "#EFE8DD")
        ]
        let allBottoms: [WardrobeGarmentSpec] = [
            WardrobeGarmentSpec(silhouette: .trousers, label: "Pleated Trousers", hex: "#1F2436"),
            WardrobeGarmentSpec(silhouette: .denim, label: "Straight Denim", hex: "#3E6FE3"),
            WardrobeGarmentSpec(silhouette: .cargoTrousers, label: "Olive Utility Pant", hex: "#6F7354"),
            WardrobeGarmentSpec(silhouette: .skirt, label: "Satin Midi Skirt", hex: "#EED5C8")
        ]
        let allShoes: [WardrobeGarmentSpec] = [
            WardrobeGarmentSpec(silhouette: .loafers, label: "Penny Loafers", hex: "#3D2B24"),
            WardrobeGarmentSpec(silhouette: .sneakers, label: "Retro Trainers", hex: "#EFE8DD"),
            WardrobeGarmentSpec(silhouette: .ankleBoots, label: "Chelsea Boots", hex: "#1F2436"),
            WardrobeGarmentSpec(silhouette: .balletFlats, label: "Oxblood Flats", hex: "#6B2D38")
        ]
        let allBags: [WardrobeGarmentSpec] = [
            WardrobeGarmentSpec(silhouette: .toteBag, label: "Leather Tote", hex: "#C48A69"),
            WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Crescent Bag", hex: "#1F2436")
        ]
        let allAccents: [WardrobeGarmentSpec?] = [
            nil,
            nil,
            WardrobeGarmentSpec(silhouette: .sunglasses, label: "Tortoise Frames", hex: "#3D2B24"),
            nil,
            WardrobeGarmentSpec(silhouette: .silkScarf, label: "Silk Twill Scarf", hex: "#E0533C")
        ]

        let palette = ["#C48A69", "#1F2436", "#4EA374", "#E0533C", "#6B2D38"]
        let seed = stableHash(option.title)
        let c1 = palette[seed % palette.count]
        let c2 = category == .colorPalette ? palette[(seed + 1) % palette.count] : "#EFE8DD"
        let c3 = palette[(seed + 2) % palette.count]

        return WardrobeLookFormula(
            tops: allTops,
            bottoms: allBottoms,
            shoes: allShoes,
            bags: allBags,
            accents: allAccents,
            swatches: [c1, c2, c3],
            notes: [
                "Anchor today's edit around \(option.title), pairing rich natural textiles with sculptural leather accents.",
                "Style \(option.title) with balanced proportions—mix relaxed tailoring and warm statement pieces."
            ],
            isCustomFallback: true
        )
    }

    private static func stableHash(_ text: String) -> Int {
        abs(text.unicodeScalars.reduce(0) { ($0 &* 31) &+ Int($1.value) })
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

/// Warm Cream, Crisp Charcoal Ink & Joyful Pastel color-blocked theme tokens.
enum StyleTheme {
    /// Warm Alabaster Cream main canvas (#F7F5EE)
    static let background = Color(hex: "#F7F5EE")
    /// Crisp Pure White card & pill surface (#FFFFFF)
    static let cardBackground = Color(hex: "#FFFFFF")
    /// Warm Sand segmented & secondary pill surface (#ECE9DF)
    static let subtleSurface = Color(hex: "#ECE9DF")
    /// Warm Studio Paper Mat (#F7F5EE) for crisp garment cutouts
    static let specimenMat = Color(hex: "#F7F5EE")
    /// Deep Charcoal Ink (#161618) for active pills, dark dock, and bold titles
    static let specimenInk = Color(hex: "#161618")
    /// Subtle cream tag fill (#F2EFE6)
    static let tagBackground = Color(hex: "#F2EFE6")
    /// Crisp subtle charcoal hairline border
    static let border = Color(hex: "#161618").opacity(0.10)
    /// Deep Charcoal primary text (#161618)
    static let primaryText = Color(hex: "#161618")
    /// Warm Slate secondary text & metadata (#6B6860)
    static let secondaryText = Color(hex: "#6B6860")
    /// Coral-Rose accent (#E66B5B)
    static let accentTerracotta = Color(hex: "#E66B5B")
    /// Fresh Emerald logged confirmation tint (#3DA368)
    static let addButtonGreen = Color(hex: "#3DA368")

    /// Moodboard Pastel Color-Blocking Tokens
    static let pastelYellow = Color(hex: "#F6DB6F")
    static let pastelPink = Color(hex: "#F3BCE0")
    static let pastelBlue = Color(hex: "#A9C8F5")
    static let pastelMint = Color(hex: "#BBE093")
    static let pastelLavender = Color(hex: "#C9BDF4")
    static let pastelPeach = Color(hex: "#F6BC8E")
    static let dockBackground = Color(hex: "#161618")

    static let pastelAccents: [Color] = [
        pastelYellow,
        pastelPink,
        pastelBlue,
        pastelMint,
        pastelLavender,
        pastelPeach
    ]

    static func pastelAccent(for key: String) -> Color {
        let hash = abs(key.unicodeScalars.reduce(0) { ($0 &* 31) &+ Int($1.value) })
        return pastelAccents[hash % pastelAccents.count]
    }

    /// Wheel slice fill and contrasting label text pair.
    struct SliceAppearance {
        let fill: Color
        let text: Color
    }

    /// Pastel wheel slice palette matching the moodboard's color-blocked aesthetic.
    static let atelierPalette: [SliceAppearance] = [
        SliceAppearance(fill: pastelYellow, text: specimenInk),
        SliceAppearance(fill: pastelPink, text: specimenInk),
        SliceAppearance(fill: pastelBlue, text: specimenInk),
        SliceAppearance(fill: pastelMint, text: specimenInk),
        SliceAppearance(fill: pastelLavender, text: specimenInk),
        SliceAppearance(fill: pastelPeach, text: specimenInk)
    ]

    /// Pastel dot accents for Customize Dial rows.
    static let slicePalette: [SliceAppearance] = atelierPalette

    /// Returns a pastel dial slice color while avoiding adjacent duplicates.
    static func atelierSliceAppearance(
        at index: Int,
        totalCount: Int,
        isHighlighted: Bool = false
    ) -> SliceAppearance {
        if isHighlighted {
            return SliceAppearance(
                fill: specimenInk,
                text: Color.white
            )
        }
        let paletteCount = atelierPalette.count
        var colorIndex = index % paletteCount
        if totalCount > 1 && index == totalCount - 1 && colorIndex == 0 {
            colorIndex = 1
        }
        return atelierPalette[colorIndex]
    }

    /// Returns a pastel swatch color for list dot indicators.
    static func sliceAppearance(at index: Int, totalCount: Int) -> SliceAppearance {
        let paletteCount = slicePalette.count
        var colorIndex = index % paletteCount
        if totalCount > 1 && index == totalCount - 1 && colorIndex == 0 {
            colorIndex = 1
        }
        return slicePalette[colorIndex]
    }
}

/// Curated catalog of 38 built-in fashion presets (14 Daily Outfits, 12 Vibes, 12 Color Palettes).
enum StylePresets {
    static func defaults(for category: StyleCategory) -> [StyleOption] {
        switch category {
        case .dailyOutfit:
            return [
                StyleOption(title: "Casual Chic", tags: ["Relaxed", "Polished", "Everyday"], symbolName: "tshirt.fill"),
                StyleOption(title: "Parisian Trench", tags: ["Tailored", "Classic", "Rain-Ready"], symbolName: "cloud.rain.fill"),
                StyleOption(title: "Cozy Knit", tags: ["Textured", "Warm", "Layered"], symbolName: "cloud.fill"),
                StyleOption(title: "City Moto", tags: ["Leather", "Edgy", "Sharp"], symbolName: "bolt.fill"),
                StyleOption(title: "Silk Slip Evening", tags: ["Fluid", "Satin", "Elevated"], symbolName: "moon.stars.fill"),
                StyleOption(title: "Minimalist Black", tags: ["Sleek", "Timeless", "Tailored"], symbolName: "square.stack.3d.up.fill"),
                StyleOption(title: "Vintage Denim", tags: ["Classic", "Effortless", "Relaxed"], symbolName: "tag.fill"),
                StyleOption(title: "Coastal Linen", tags: ["Breezy", "Sunlit", "Organic"], symbolName: "sun.max.fill"),
                StyleOption(title: "Prep School Layer", tags: ["Cardigan", "Loafers", "Crisp"], symbolName: "book.closed.fill"),
                StyleOption(title: "Streetwear", tags: ["Utility", "Oversized", "Cool"], symbolName: "shoeprints.fill"),
                StyleOption(title: "Studio Athleisure", isEnabled: false, tags: ["Sporty", "Off-Duty", "Easy"], symbolName: "figure.walk"),
                StyleOption(title: "Soft Pastel", isEnabled: false, tags: ["Airy", "Fresh", "Romantic"], symbolName: "sparkles"),
                StyleOption(title: "Riviera Scarf Edit", isEnabled: false, tags: ["Silk", "Chic", "Warm"], symbolName: "wind"),
                StyleOption(title: "Gallery Minimal", isEnabled: false, tags: ["Clean", "Sculpted", "Modern"], symbolName: "rectangle.portrait.fill"),
                StyleOption(title: "Berry & Poplin Edit", isEnabled: false, tags: ["Cool Tone", "Crisp", "Tailored"], symbolName: "drop.fill"),
                StyleOption(title: "Ivory & Sage Layer", isEnabled: false, tags: ["Warm Tone", "Soft", "Fresh"], symbolName: "leaf.fill"),
                StyleOption(title: "Terracotta & Cream", isEnabled: false, tags: ["Sunlit", "Golden", "Warm"], symbolName: "sun.max.fill"),
                StyleOption(title: "Olive & Espresso", isEnabled: false, tags: ["Olive Tone", "Earthy", "Polished"], symbolName: "tree.fill"),
                StyleOption(title: "Cobalt & Crisp White", isEnabled: false, tags: ["Contrast", "Radiant", "Clean"], symbolName: "sparkles")
            ]

        case .vibe:
            return [
                StyleOption(title: "Effortless Parisian", tags: ["Chic", "Undone", "Classic"], symbolName: "sparkles"),
                StyleOption(title: "Clean Girl", tags: ["Minimal", "Sleek", "Fresh"], symbolName: "drop.fill"),
                StyleOption(title: "90s Vintage", tags: ["Retro", "Cool", "Nostalgic"], symbolName: "camera.fill"),
                StyleOption(title: "Quiet Luxury", tags: ["Refined", "Neutral", "Elevated"], symbolName: "crown.fill"),
                StyleOption(title: "Espresso Atelier", tags: ["Warm", "Silk", "Artisanal"], symbolName: "cup.and.saucer.fill"),
                StyleOption(title: "Downtown Edge", tags: ["Moto", "Crisp", "Urban"], symbolName: "bolt.fill"),
                StyleOption(title: "Cozy Creative", tags: ["Artsy", "Soft", "Expressive"], symbolName: "paintbrush.fill"),
                StyleOption(title: "Off-Duty Model", tags: ["Relaxed", "Denim", "Trench"], symbolName: "star.fill"),
                StyleOption(title: "Riviera Morning", tags: ["Linen", "Sunlit", "Airy"], symbolName: "sun.horizon.fill"),
                StyleOption(title: "Bold Monochrome", tags: ["Sharp", "Contrast", "Modern"], symbolName: "circle.lefthalf.filled"),
                StyleOption(title: "Gallery Minimal", isEnabled: false, tags: ["Architectural", "Poplin", "Calm"], symbolName: "square.fill"),
                StyleOption(title: "Warm Editorial", isEnabled: false, tags: ["Rich", "Tonal", "Curated"], symbolName: "book.fill")
            ]

        case .colorPalette:
            return [
                StyleOption(title: "Cream & Camel", tags: ["Warm", "Tonal", "Soft"], symbolName: "paintpalette.fill"),
                StyleOption(title: "All Black", tags: ["Sharp", "Sleek", "Effortless"], symbolName: "moon.fill"),
                StyleOption(title: "Sage & White", tags: ["Crisp", "Organic", "Calm"], symbolName: "leaf.fill"),
                StyleOption(title: "Olive & Espresso", tags: ["Earthy", "Utility", "Rich"], symbolName: "tree.fill"),
                StyleOption(title: "Burgundy & Charcoal", tags: ["Moody", "Oxblood", "Elevated"], symbolName: "drop.fill"),
                StyleOption(title: "Denim & Grey", tags: ["Balanced", "Casual", "Cool"], symbolName: "swatchpalette.fill"),
                StyleOption(title: "Terracotta & Linen", tags: ["Earthy", "Sunlit", "Relaxed"], symbolName: "sun.horizon.fill"),
                StyleOption(title: "Blush & Navy", tags: ["Romantic", "Tailored", "Polished"], symbolName: "heart.fill"),
                StyleOption(title: "Oatmeal & Noir", tags: ["Contrast", "Soft", "Chic"], symbolName: "circle.lefthalf.filled"),
                StyleOption(title: "Butter & Denim", tags: ["Bright", "Vintage", "Fresh"], symbolName: "sun.max.fill"),
                StyleOption(title: "Slate & Ivory", isEnabled: false, tags: ["Minimal", "Crisp", "Tonal"], symbolName: "rectangle.fill"),
                StyleOption(title: "Sand & Gold", isEnabled: false, tags: ["Luminous", "Warm", "Classic"], symbolName: "sparkles")
            ]
        }
    }

    static var allDefaults: [StyleCategory: [StyleOption]] {
        Dictionary(uniqueKeysWithValues: StyleCategory.allCases.map { ($0, defaults(for: $0)) })
    }
}

// MARK: - Manual Skin Tone Outfit Advisor

/// General manual skin-tone & undertone profiles for personalized outfit suggestions.
enum SkinToneCategory: String, CaseIterable, Identifiable, Codable {
    case fairCool = "Fair Cool"
    case lightWarm = "Light Warm"
    case mediumOlive = "Medium Olive"
    case tanGolden = "Tan Golden"
    case deepRich = "Deep Rich"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fairCool: return "Fair · Cool"
        case .lightWarm: return "Light · Warm"
        case .mediumOlive: return "Medium · Olive"
        case .tanGolden: return "Tan · Golden"
        case .deepRich: return "Deep · Rich"
        }
    }

    var shortLabel: String { rawValue }

    var undertoneSummary: String {
        switch self {
        case .fairCool: return "Rosy or porcelain undertone"
        case .lightWarm: return "Peachy or golden ivory undertone"
        case .mediumOlive: return "Balanced olive or toasted almond"
        case .tanGolden: return "Amber, honey, or warm bronze"
        case .deepRich: return "Espresso, plum, or rich mahogany"
        }
    }

    var swatchHex: String {
        switch self {
        case .fairCool: return "#F5D9CE"
        case .lightWarm: return "#E8C2A2"
        case .mediumOlive: return "#C99E76"
        case .tanGolden: return "#A6754F"
        case .deepRich: return "#6D4735"
        }
    }

    var bestColorCue: String {
        switch self {
        case .fairCool:
            return "Crisp white, navy, berry, cool denim & silver hardware"
        case .lightWarm:
            return "Warm ivory, camel, soft sage, terracotta & gold accents"
        case .mediumOlive:
            return "Olive, espresso, oatmeal cream, cognac & brushed brass"
        case .tanGolden:
            return "Cream, terracotta rust, satin champagne, caramel & gold"
        case .deepRich:
            return "Bright white, cobalt denim, oxblood, charcoal & bold contrast"
        }
    }

    var flatteringSwatches: [String] {
        switch self {
        case .fairCool: return ["#FFFFFF", "#1F2436", "#6B2D38", "#3E6FE3"]
        case .lightWarm: return ["#FBF5EC", "#D6C5AD", "#9CAF96", "#C48A69"]
        case .mediumOlive: return ["#6F7354", "#4A322B", "#EFE8DD", "#C48A69"]
        case .tanGolden: return ["#FBF5EC", "#E0533C", "#C48A69", "#EED5C8"]
        case .deepRich: return ["#FFFFFF", "#3E6FE3", "#6B2D38", "#1F2436"]
        }
    }
}

enum StyleOccasion: String, CaseIterable, Identifiable {
    case all = "Any Mood"
    case work = "Work & Polish"
    case casual = "Casual & Easy"
    case evening = "Evening"

    var id: String { rawValue }
}

struct SkinToneRecommendation: Identifiable, Equatable {
    let id: UUID
    let option: StyleOption
    let category: StyleCategory
    let occasion: StyleOccasion
    let whyItWorks: String
    let board: EditorialLookBoard

    init(
        option: StyleOption,
        category: StyleCategory = .dailyOutfit,
        occasion: StyleOccasion,
        whyItWorks: String
    ) {
        self.id = option.id
        self.option = option
        self.category = category
        self.occasion = occasion
        self.whyItWorks = whyItWorks
        self.board = EditorialLookBoard.board(for: option, category: category)
    }
}

enum SkinToneAdvisor {
    private struct CuratedMatch {
        let title: String
        let occasion: StyleOccasion
        let reason: String
    }

    private static let catalog: [SkinToneCategory: [CuratedMatch]] = [
        .fairCool: [
            CuratedMatch(
                title: "Berry & Poplin Edit",
                occasion: .work,
                reason: "Crisp optic white and navy lift cool undertones, while oxblood flats add rich berry contrast."
            ),
            CuratedMatch(
                title: "Cobalt & Crisp White",
                occasion: .casual,
                reason: "Bright white and cobalt denim bring instant clarity without washing out porcelain skin."
            ),
            CuratedMatch(
                title: "Minimalist Black",
                occasion: .work,
                reason: "Architectural black tailoring and sharp poplin create a clean, high-clarity frame."
            ),
            CuratedMatch(
                title: "City Moto",
                occasion: .evening,
                reason: "Cool black calfskin and straight denim complement rosy undertones cleanly."
            )
        ],
        .lightWarm: [
            CuratedMatch(
                title: "Ivory & Sage Layer",
                occasion: .work,
                reason: "Muted sage knitwear and warm ivory brighten peachy undertones softly without harshness."
            ),
            CuratedMatch(
                title: "Terracotta & Cream",
                occasion: .casual,
                reason: "Sunlit terracotta and camel tailoring bring out golden warmth in light complexions."
            ),
            CuratedMatch(
                title: "Parisian Trench",
                occasion: .work,
                reason: "Stone beige trench tones and cognac leather echo warm ivory skin effortlessly."
            ),
            CuratedMatch(
                title: "Silk Slip Evening",
                occasion: .evening,
                reason: "Warm espresso satin and linen camel layering feel softer and richer than stark black."
            )
        ],
        .mediumOlive: [
            CuratedMatch(
                title: "Olive & Espresso",
                occasion: .work,
                reason: "Earthy olive and deep espresso pair seamlessly with neutral-warm olive undertones."
            ),
            CuratedMatch(
                title: "Ivory & Sage Layer",
                occasion: .casual,
                reason: "Soft sage green and warm cream amplify natural olive radiance without yellowing."
            ),
            CuratedMatch(
                title: "Casual Chic",
                occasion: .work,
                reason: "Camel blazer tailoring over warm poplin keeps medium-olive skin luminous."
            ),
            CuratedMatch(
                title: "Silk Slip Evening",
                occasion: .evening,
                reason: "Espresso bias silk and oxblood accessories bring rich evening warmth."
            )
        ],
        .tanGolden: [
            CuratedMatch(
                title: "Terracotta & Cream",
                occasion: .casual,
                reason: "Warm cream and burnt terracotta make honey and golden-bronze undertones glow."
            ),
            CuratedMatch(
                title: "Olive & Espresso",
                occasion: .work,
                reason: "Rich espresso, camel linen, and olive tailoring complement warm bronze depth."
            ),
            CuratedMatch(
                title: "Coastal Linen",
                occasion: .casual,
                reason: "Airy white shirting against warm caramel leather creates sunlit contrast."
            ),
            CuratedMatch(
                title: "Silk Slip Evening",
                occasion: .evening,
                reason: "Champagne satin and warm leather highlight golden warmth after dusk."
            )
        ],
        .deepRich: [
            CuratedMatch(
                title: "Cobalt & Crisp White",
                occasion: .casual,
                reason: "Optic white and vibrant cobalt denim pop boldly against deep, rich complexions."
            ),
            CuratedMatch(
                title: "Berry & Poplin Edit",
                occasion: .work,
                reason: "Crisp white shirting and deep oxblood bring luminous high-contrast polish."
            ),
            CuratedMatch(
                title: "Terracotta & Cream",
                occasion: .casual,
                reason: "Rich terracotta rust and warm cream illuminate deep undertones with warm vibrancy."
            ),
            CuratedMatch(
                title: "Silk Slip Evening",
                occasion: .evening,
                reason: "Champagne satin and deep oxblood leather create radiant evening contrast."
            )
        ]
    ]

    static func recommendations(
        for tone: SkinToneCategory,
        occasion: StyleOccasion = .all,
        availableOptions: [StyleOption] = StylePresets.defaults(for: .dailyOutfit)
    ) -> [SkinToneRecommendation] {
        let entries = catalog[tone] ?? []
        let filtered = occasion == .all ? entries : entries.filter { $0.occasion == occasion }
        let source = filtered.isEmpty ? entries : filtered

        return source.map { item in
            let resolvedOption = availableOptions.first(where: {
                $0.title.caseInsensitiveCompare(item.title) == .orderedSame
            }) ?? StyleOption(title: item.title, isEnabled: true, tags: ["Tone Match", item.occasion.rawValue], symbolName: "sparkles")

            return SkinToneRecommendation(
                option: resolvedOption,
                category: .dailyOutfit,
                occasion: item.occasion,
                whyItWorks: item.reason
            )
        }
    }

    static func recommendedTitles(for tone: SkinToneCategory) -> Set<String> {
        Set((catalog[tone] ?? []).map { $0.title.lowercased() })
    }

    static func matchNote(for optionTitle: String, tone: SkinToneCategory) -> (isStrongMatch: Bool, badge: String, tip: String) {
        let entries = catalog[tone] ?? []
        if let matched = entries.first(where: { $0.title.caseInsensitiveCompare(optionTitle) == .orderedSame }) {
            return (true, "\(tone.shortLabel.uppercased()) MATCH", matched.reason)
        }

        let lower = optionTitle.lowercased()
        switch tone {
        case .fairCool:
            if lower.contains("black") || lower.contains("navy") || lower.contains("denim") || lower.contains("slate") || lower.contains("blush") || lower.contains("burgundy") {
                return (true, "COOL TONE MATCH", "Crisp cool contrast flatters fair rosy undertones—add silver or white poplin near your collar.")
            }
            return (false, "STYLING TIP", "Pair warm pieces with crisp white shirting or cool denim near your face to balance fair cool undertones.")
        case .lightWarm:
            if lower.contains("trench") || lower.contains("camel") || lower.contains("cream") || lower.contains("sage") || lower.contains("knit") || lower.contains("sand") {
                return (true, "WARM TONE MATCH", "Soft warm neutrals and sage tones brighten golden-peach undertones naturally.")
            }
            return (false, "STYLING TIP", "Swap stark white for warm ivory or layer a camel blazer over darker pieces to keep light warm skin glowing.")
        case .mediumOlive:
            if lower.contains("olive") || lower.contains("espresso") || lower.contains("sage") || lower.contains("casual") || lower.contains("linen") || lower.contains("oatmeal") {
                return (true, "OLIVE TONE MATCH", "Earthy olive, espresso, and creamy neutrals blend seamlessly with olive undertones.")
            }
            return (false, "STYLING TIP", "Anchor bright or cool shades with cognac leather, espresso shoes, or brushed gold accessories.")
        case .tanGolden:
            if lower.contains("terracotta") || lower.contains("camel") || lower.contains("butter") || lower.contains("coastal") || lower.contains("riviera") || lower.contains("sand") {
                return (true, "GOLDEN TONE MATCH", "Warm cream, sunlit rust, and caramel leather bring out rich golden undertones.")
            }
            return (false, "STYLING TIP", "Add warm ivory, champagne satin, or a printed silk scarf near your neckline to echo golden warmth.")
        case .deepRich:
            if lower.contains("white") || lower.contains("burgundy") || lower.contains("denim") || lower.contains("coastal") || lower.contains("espresso") || lower.contains("slip") {
                return (true, "RICH TONE MATCH", "Crisp contrast and jewel-like oxblood or cobalt hues shine on deep complexions.")
            }
            return (false, "STYLING TIP", "Bring bright cream, cobalt denim, or rich oxblood leather into the mix for luminous contrast.")
        }
    }
}
