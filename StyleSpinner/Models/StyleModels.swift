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

/// Preview display mode inside Today's Pick spread.
enum LookPreviewMode: String, CaseIterable, Identifiable {
    case flatLay = "Flat-Lay"
    case onModel = "On Model"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .flatLay: return "square.grid.2x2"
        case .onModel: return "figure.stand"
        }
    }
}

/// Body-zone anchor presets for wearing a personal wardrobe cutout directly on the model.
enum ModelFitZone: String, CaseIterable, Codable, Identifiable {
    case upper = "Upper"
    case full = "Full"
    case lower = "Lower"
    case side = "Side"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .upper: return "tshirt"
        case .full: return "figure.stand"
        case .lower: return "figure.walk"
        case .side: return "handbag"
        }
    }
}

/// Persisted normalized placement and scale of a personal piece worn on the model lookbook photo.
struct ModelOverlayPlacement: Codable, Equatable {
    var xRatio: CGFloat
    var yRatio: CGFloat
    var scale: CGFloat
    var zone: ModelFitZone

    init(
        xRatio: CGFloat,
        yRatio: CGFloat,
        scale: CGFloat,
        zone: ModelFitZone
    ) {
        self.xRatio = min(max(xRatio, 0.14), 0.86)
        self.yRatio = min(max(yRatio, 0.16), 0.86)
        self.scale = min(max(scale, 0.45), 2.2)
        self.zone = zone
    }
}

private struct CuratedLook {
    let top: WardrobeGarmentSpec
    let bottom: WardrobeGarmentSpec
    let shoe: WardrobeGarmentSpec
    let bag: WardrobeGarmentSpec
    let accent: WardrobeGarmentSpec?
    let swatches: [String]
    let notes: [String]
    let modelLookAssetName: String

    var requiredSilhouettes: Set<GarmentSilhouette> {
        var set: Set<GarmentSilhouette> = [
            top.silhouette,
            bottom.silhouette,
            shoe.silhouette,
            bag.silhouette
        ]
        if let accent {
            set.insert(accent.silhouette)
        }
        return set
    }
}

/// Complete editorial board configuration: flat-lay pieces, swatch palette, stylist note, and on-model preview.
struct EditorialLookBoard: Equatable {
    let stylistNote: String
    let swatches: [String]
    let pieces: [FlatLayPiece]
    let modelLookAssetName: String

    static let allModelLookAssetNames: [String] = [
        "model_casual_chic",
        "model_parisian_trench",
        "model_city_moto",
        "model_silk_slip",
        "model_cozy_knit",
        "model_streetwear",
        "model_riviera_denim",
        "model_minimalist_black"
    ]

    /// Exact wardrobe silhouette sets visibly worn by the model in each studio lookbook photograph.
    static func studioOutfitSilhouettes(forModelAssetName assetName: String) -> [Set<GarmentSilhouette>] {
        allCuratedLooks
            .filter { $0.modelLookAssetName == assetName }
            .map(\.requiredSilhouettes)
    }

    static func board(
        for option: StyleOption,
        category: StyleCategory,
        variation: Int = 0
    ) -> EditorialLookBoard {
        let curatedLooks = resolveCuratedLooks(for: option, category: category)
        let seed = stableHash(option.title)
        let v = abs(variation)
        let look = curatedLooks[v % curatedLooks.count]
        let note = look.notes[(seed + v) % look.notes.count]

        let pieces = composeLayout(
            top: look.top,
            bottom: look.bottom,
            shoe: look.shoe,
            bag: look.bag,
            accent: look.accent,
            layoutVariant: (seed + v) % 3
        )

        return EditorialLookBoard(
            stylistNote: note,
            swatches: look.swatches,
            pieces: pieces,
            modelLookAssetName: look.modelLookAssetName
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

    // MARK: - Synchronized 1:1 Studio Lookbook Catalog (Flat-Lay <-> On Model)

    private static let casualChicLook = CuratedLook(
        top: WardrobeGarmentSpec(silhouette: .blazer, label: "Camel Linen Blazer", hex: "#C48A69"),
        bottom: WardrobeGarmentSpec(silhouette: .trousers, label: "Navy Pleated Pant", hex: "#1F2436"),
        shoe: WardrobeGarmentSpec(silhouette: .loafers, label: "Penny Loafers", hex: "#3D2B24"),
        bag: WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Leather Tote", hex: "#C48A69"),
        accent: nil,
        swatches: ["#C48A69", "#FBF5EC", "#1F2436"],
        notes: [
            "Pair a relaxed camel blazer with navy pleated trousers, cognac leather tote, and penny loafers.",
            "Let quiet luxury speak through crisp white shirting, tailored wool, and warm caramel leather."
        ],
        modelLookAssetName: "model_casual_chic"
    )

    private static let parisianTrenchLook = CuratedLook(
        top: WardrobeGarmentSpec(silhouette: .trenchCoat, label: "Stone Trench Coat", hex: "#D6C5AD"),
        bottom: WardrobeGarmentSpec(silhouette: .denim, label: "Straight Denim", hex: "#3E6FE3"),
        shoe: WardrobeGarmentSpec(silhouette: .balletFlats, label: "Oxblood Mary Janes", hex: "#6B2D38"),
        bag: WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Crescent Crossbody", hex: "#1F2436"),
        accent: WardrobeGarmentSpec(silhouette: .silkScarf, label: "Printed Silk Scarf", hex: "#E0533C"),
        swatches: ["#D6C5AD", "#1F2436", "#6B2D38"],
        notes: [
            "Drape a stone trench over crisp ivory shirting and straight denim, finished with oxblood flats and a silk neck scarf.",
            "Left Bank formula: knotted terracotta silk, black crescent crossbody, and polished Mary Janes."
        ],
        modelLookAssetName: "model_parisian_trench"
    )

    private static let cityMotoLook = CuratedLook(
        top: WardrobeGarmentSpec(silhouette: .leatherJacket, label: "Leather Moto Jacket", hex: "#1F2436"),
        bottom: WardrobeGarmentSpec(silhouette: .denim, label: "90s Straight Denim", hex: "#3E6FE3"),
        shoe: WardrobeGarmentSpec(silhouette: .ankleBoots, label: "Chelsea Ankle Boots", hex: "#1F2436"),
        bag: WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Crescent Shoulder", hex: "#1F2436"),
        accent: WardrobeGarmentSpec(silhouette: .sunglasses, label: "Noir Oval Frames", hex: "#1F2436"),
        swatches: ["#1F2436", "#FFFFFF", "#3E6FE3"],
        notes: [
            "Contrast structured black leather over a crisp white tee and vintage denim with sleek Chelsea boots.",
            "Keep the silhouette sharp: cropped moto jacket, crescent shoulder bag, and noir oval shades."
        ],
        modelLookAssetName: "model_city_moto"
    )

    private static let silkSlipLook = CuratedLook(
        top: WardrobeGarmentSpec(silhouette: .blazer, label: "Camel Linen Blazer", hex: "#C48A69"),
        bottom: WardrobeGarmentSpec(silhouette: .slipDress, label: "Espresso Silk Slip", hex: "#4A322B"),
        shoe: WardrobeGarmentSpec(silhouette: .balletFlats, label: "Oxblood Ballet Flats", hex: "#6B2D38"),
        bag: WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Pebble Crescent Bag", hex: "#1F2436"),
        accent: nil,
        swatches: ["#4A322B", "#6B2D38", "#EED5C8"],
        notes: [
            "Draped espresso silk feels effortless after dusk—slip a camel blazer over the shoulders and add oxblood flats.",
            "Pair bias-cut chocolate satin sheen with a sculpted black bag and clean tailoring."
        ],
        modelLookAssetName: "model_silk_slip"
    )

    private static let cozyKnitLook = CuratedLook(
        top: WardrobeGarmentSpec(silhouette: .cardigan, label: "Sage Ribbed Cardigan", hex: "#9CAF96"),
        bottom: WardrobeGarmentSpec(silhouette: .skirt, label: "Champagne Midi", hex: "#EED5C8"),
        shoe: WardrobeGarmentSpec(silhouette: .balletFlats, label: "Burgundy Flats", hex: "#6B2D38"),
        bag: WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Carryall", hex: "#C48A69"),
        accent: nil,
        swatches: ["#9CAF96", "#EFE8DD", "#C48A69"],
        notes: [
            "Mix a sage ribbed cardigan with a fluid champagne satin midi skirt for warm, tactile dimension.",
            "Soft sage and champagne tones come alive with burgundy Mary Janes and a cognac leather tote."
        ],
        modelLookAssetName: "model_cozy_knit"
    )

    private static let streetwearLook = CuratedLook(
        top: WardrobeGarmentSpec(silhouette: .tee, label: "Heavyweight Boxy Tee", hex: "#FFFFFF"),
        bottom: WardrobeGarmentSpec(silhouette: .cargoTrousers, label: "Olive Utility Pant", hex: "#6F7354"),
        shoe: WardrobeGarmentSpec(silhouette: .sneakers, label: "Suede Retro Trainers", hex: "#EFE8DD"),
        bag: WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Crescent Crossbody", hex: "#1F2436"),
        accent: WardrobeGarmentSpec(silhouette: .sunglasses, label: "90s Oval Shades", hex: "#1F2436"),
        swatches: ["#6F7354", "#1F2436", "#EFE8DD"],
        notes: [
            "Balance relaxed olive utility cargo pants with a heavyweight white boxy tee and cream retro trainers.",
            "Play with utilitarian volume below, slung black crescent bag across the chest, and dark oval frames."
        ],
        modelLookAssetName: "model_streetwear"
    )

    private static let rivieraDenimLook = CuratedLook(
        top: WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Linen Button-Down", hex: "#FFFFFF"),
        bottom: WardrobeGarmentSpec(silhouette: .denim, label: "90s Straight Jeans", hex: "#3E6FE3"),
        shoe: WardrobeGarmentSpec(silhouette: .loafers, label: "Penny Loafers", hex: "#3D2B24"),
        bag: WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Leather Tote", hex: "#C48A69"),
        accent: WardrobeGarmentSpec(silhouette: .sunglasses, label: "Tortoise Oval Frames", hex: "#3D2B24"),
        swatches: ["#3E6FE3", "#FFFFFF", "#C48A69"],
        notes: [
            "Keep the denim wash vintage and high-waisted, loosened up with a crisp half-tucked linen shirt.",
            "Off-duty Riviera ease: straight-leg denim, cognac leather tote, penny loafers, and tortoise shades."
        ],
        modelLookAssetName: "model_riviera_denim"
    )

    private static let rivieraScarfLook = CuratedLook(
        top: WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Linen Button-Down", hex: "#FFFFFF"),
        bottom: WardrobeGarmentSpec(silhouette: .denim, label: "90s Straight Jeans", hex: "#3E6FE3"),
        shoe: WardrobeGarmentSpec(silhouette: .loafers, label: "Penny Loafers", hex: "#3D2B24"),
        bag: WardrobeGarmentSpec(silhouette: .toteBag, label: "Cognac Leather Tote", hex: "#C48A69"),
        accent: WardrobeGarmentSpec(silhouette: .silkScarf, label: "Printed Silk Scarf", hex: "#E0533C"),
        swatches: ["#E0533C", "#FFFFFF", "#C48A69"],
        notes: [
            "Knot a terracotta silk square around the handle of a cognac tote over relaxed linen and vintage denim.",
            "Sunlit Riviera tailoring keeps proportions airy so the printed silk scarf anchors the warm palette."
        ],
        modelLookAssetName: "model_riviera_denim"
    )

    private static let minimalistBlackLook = CuratedLook(
        top: WardrobeGarmentSpec(silhouette: .buttonShirt, label: "Architectural Poplin", hex: "#FFFFFF"),
        bottom: WardrobeGarmentSpec(silhouette: .trousers, label: "Pleated Wool Pant", hex: "#1F2436"),
        shoe: WardrobeGarmentSpec(silhouette: .ankleBoots, label: "Polished Ankle Boots", hex: "#1F2436"),
        bag: WardrobeGarmentSpec(silhouette: .crossbodyBag, label: "Sculpted Crescent", hex: "#1F2436"),
        accent: nil,
        swatches: ["#1F2436", "#6E6862", "#FFFFFF"],
        notes: [
            "Monochrome feels richest through texture contrast: crisp white poplin, pleated black wool, and calfskin.",
            "Strip away visual noise—let sharp trouser pleats and sculptural black leather carry the silhouette."
        ],
        modelLookAssetName: "model_minimalist_black"
    )

    private static let allCuratedLooks: [CuratedLook] = [
        casualChicLook,
        parisianTrenchLook,
        cityMotoLook,
        silkSlipLook,
        cozyKnitLook,
        streetwearLook,
        rivieraDenimLook,
        minimalistBlackLook,
        rivieraScarfLook
    ]

    private static func resolveCuratedLooks(for option: StyleOption, category: StyleCategory) -> [CuratedLook] {
        let key = option.title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        // Explicit 1:1 mapping for all 38 built-in presets (index 0 = exact visual match on model & flat-lay;
        // subsequent indices cycle cohesive editorial pairings where both flat-lay and model swap together).
        let exactByTitle: [String: [CuratedLook]] = [
            // Daily Outfit (14)
            "casual chic": [casualChicLook, rivieraDenimLook, minimalistBlackLook],
            "parisian trench": [parisianTrenchLook, casualChicLook, rivieraScarfLook],
            "cozy knit": [cozyKnitLook, casualChicLook, silkSlipLook],
            "city moto": [cityMotoLook, streetwearLook, minimalistBlackLook],
            "silk slip evening": [silkSlipLook, minimalistBlackLook, cozyKnitLook],
            "minimalist black": [minimalistBlackLook, cityMotoLook, casualChicLook],
            "vintage denim": [rivieraDenimLook, cityMotoLook, parisianTrenchLook],
            "coastal linen": [rivieraDenimLook, casualChicLook, cozyKnitLook],
            "prep school layer": [casualChicLook, cozyKnitLook, rivieraScarfLook],
            "streetwear": [streetwearLook, cityMotoLook, rivieraDenimLook],
            "studio athleisure": [streetwearLook, cityMotoLook, cozyKnitLook],
            "soft pastel": [cozyKnitLook, rivieraScarfLook, silkSlipLook],
            "riviera scarf edit": [rivieraScarfLook, parisianTrenchLook, casualChicLook],
            "gallery minimal": [minimalistBlackLook, casualChicLook, silkSlipLook],

            // Vibe (12)
            "effortless parisian": [parisianTrenchLook, rivieraScarfLook, casualChicLook],
            "clean girl": [minimalistBlackLook, casualChicLook, cozyKnitLook],
            "90s vintage": [rivieraDenimLook, cityMotoLook, streetwearLook],
            "quiet luxury": [casualChicLook, silkSlipLook, minimalistBlackLook],
            "espresso atelier": [silkSlipLook, casualChicLook, parisianTrenchLook],
            "downtown edge": [cityMotoLook, streetwearLook, minimalistBlackLook],
            "cozy creative": [cozyKnitLook, streetwearLook, parisianTrenchLook],
            "off-duty model": [rivieraDenimLook, cityMotoLook, parisianTrenchLook],
            "riviera morning": [rivieraScarfLook, rivieraDenimLook, casualChicLook],
            "bold monochrome": [minimalistBlackLook, cityMotoLook, streetwearLook],
            "warm editorial": [casualChicLook, silkSlipLook, parisianTrenchLook],

            // Color Palette (12)
            "cream & camel": [casualChicLook, cozyKnitLook, parisianTrenchLook],
            "all black": [minimalistBlackLook, cityMotoLook, silkSlipLook],
            "sage & white": [cozyKnitLook, streetwearLook, rivieraDenimLook],
            "olive & espresso": [streetwearLook, silkSlipLook, casualChicLook],
            "burgundy & charcoal": [silkSlipLook, parisianTrenchLook, cozyKnitLook],
            "denim & grey": [cityMotoLook, rivieraDenimLook, parisianTrenchLook],
            "terracotta & linen": [rivieraScarfLook, casualChicLook, parisianTrenchLook],
            "blush & navy": [casualChicLook, cozyKnitLook, silkSlipLook],
            "oatmeal & noir": [minimalistBlackLook, casualChicLook, cozyKnitLook],
            "butter & denim": [rivieraDenimLook, rivieraScarfLook, parisianTrenchLook],
            "slate & ivory": [minimalistBlackLook, casualChicLook, rivieraDenimLook],
            "sand & gold": [casualChicLook, silkSlipLook, cozyKnitLook]
        ]

        if let exact = exactByTitle[key] {
            return exact
        }

        // Keyword matching for custom user-added options
        if key.contains("trench") || key.contains("parisian") {
            return [parisianTrenchLook, casualChicLook, rivieraScarfLook]
        }
        if key.contains("moto") || key.contains("leather") || key.contains("downtown") {
            return [cityMotoLook, streetwearLook, minimalistBlackLook]
        }
        if key.contains("slip") || key.contains("evening") || key.contains("espresso") || key.contains("burgundy") {
            return [silkSlipLook, minimalistBlackLook, cozyKnitLook]
        }
        if key.contains("knit") || key.contains("cardigan") || key.contains("sage") || key.contains("pastel") {
            return [cozyKnitLook, casualChicLook, silkSlipLook]
        }
        if key.contains("street") || key.contains("cargo") || key.contains("olive") || key.contains("athleisure") {
            return [streetwearLook, cityMotoLook, rivieraDenimLook]
        }
        if key.contains("scarf") || key.contains("terracotta") {
            return [rivieraScarfLook, parisianTrenchLook, casualChicLook]
        }
        if key.contains("denim") || key.contains("90s") || key.contains("vintage") || key.contains("riviera") || key.contains("linen") {
            return [rivieraDenimLook, cityMotoLook, parisianTrenchLook]
        }
        if key.contains("black") || key.contains("monochrome") || key.contains("minimal") || key.contains("noir") {
            return [minimalistBlackLook, cityMotoLook, casualChicLook]
        }
        if key.contains("casual") || key.contains("blazer") || key.contains("camel") || key.contains("luxury") {
            return [casualChicLook, rivieraDenimLook, silkSlipLook]
        }

        // Custom fallback: pick a cohesive synchronized sequence from the 8 studio looks
        let primaryPool: [CuratedLook] = [
            casualChicLook,
            parisianTrenchLook,
            cityMotoLook,
            silkSlipLook,
            cozyKnitLook,
            streetwearLook,
            rivieraDenimLook,
            minimalistBlackLook
        ]
        let seed = stableHash("\(category.rawValue)|\(key)")
        let startIndex = seed % primaryPool.count
        return (0..<3).map { offset in
            primaryPool[(startIndex + offset) % primaryPool.count]
        }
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
                StyleOption(title: "Gallery Minimal", isEnabled: false, tags: ["Clean", "Sculpted", "Modern"], symbolName: "rectangle.portrait.fill")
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
