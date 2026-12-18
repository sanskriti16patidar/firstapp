//
//  ModelLookPreviewView.swift
//  StyleSpinner
//
//  Clean editorial on-model lookbook image preview and full-screen inspection modal,
//  showing how the selected outfit drapes on a model alongside its key garment pieces.
//

import PhotosUI
import SwiftUI
import UIKit

struct ModelLookPreviewView: View {
    let title: String
    let board: EditorialLookBoard
    var isImportingPhoto: Bool = false
    var customImageProvider: ((String) -> UIImage?)? = nil
    var modelPlacementProvider: ((String, UIImage?, ModelBodyAnchors) -> ModelOverlayPlacement)? = nil
    var onUpdateModelPlacement: ((ModelOverlayPlacement, String) -> Void)? = nil
    var onSelectFitZone: ((ModelFitZone, String, ModelBodyAnchors) -> Void)? = nil
    var onResetModelPlacement: ((String, UIImage?, ModelBodyAnchors) -> Void)? = nil
    var onRestyle: (() -> Void)? = nil
    var onImportPhotoData: ((Data) -> Void)? = nil
    var onRemoveCustomPiece: ((UUID) -> Void)? = nil

    @State private var showFullScreen: Bool = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedPieceID: String?
    @State private var bodyAnchors: ModelBodyAnchors = .studioDefault

    private var customPieces: [FlatLayPiece] {
        board.pieces.filter { $0.customImageFileName != nil }
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                ModelTryOnCanvas(
                    board: board,
                    customPieces: customPieces,
                    bodyAnchors: bodyAnchors,
                    selectedPieceID: $selectedPieceID,
                    customImageProvider: customImageProvider,
                    modelPlacementProvider: modelPlacementProvider,
                    onUpdateModelPlacement: onUpdateModelPlacement,
                    onRemoveCustomPiece: onRemoveCustomPiece,
                    onBackgroundTap: {
                        if selectedPieceID != nil {
                            selectedPieceID = nil
                        } else {
                            showFullScreen = true
                        }
                    }
                )

                // Top-left swatches/ON MODEL pill & top-right action controls
                VStack {
                    HStack(spacing: 6) {
                        HStack(spacing: 5) {
                            HStack(spacing: 3.5) {
                                ForEach(board.swatches, id: \.self) { hex in
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 9, height: 9)
                                        .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 0.75))
                                }
                            }

                            Text("ON MODEL")
                                .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                                .tracking(0.5)
                                .foregroundStyle(Color.white.opacity(0.92))
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(StyleTheme.specimenInk.opacity(0.88)))
                        .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.75))

                        Spacer(minLength: 4)

                        HStack(spacing: 5) {
                            if let onRestyle {
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                        onRestyle()
                                    }
                                } label: {
                                    HStack(spacing: 3.5) {
                                        Image(systemName: "wand.and.stars")
                                            .font(.system(size: 10, weight: .medium))
                                        Text("Restyle")
                                            .font(.system(size: 10, weight: .medium))
                                    }
                                    .foregroundStyle(Color.white)
                                    .padding(.horizontal, 8)
                                    .frame(height: 26)
                                    .background(Capsule().fill(StyleTheme.specimenInk.opacity(0.88)))
                                    .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.75))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Restyle outfit pairing")
                            }

                            if onImportPhotoData != nil {
                                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                    HStack(spacing: 3.5) {
                                        if isImportingPhoto {
                                            ProgressView()
                                                .scaleEffect(0.62)
                                                .tint(Color.white)
                                        } else {
                                            Image(systemName: "photo.badge.plus")
                                                .font(.system(size: 10, weight: .medium))
                                        }
                                        Text(isImportingPhoto ? "Cutting..." : "My Piece")
                                            .font(.system(size: 10, weight: .medium))
                                    }
                                    .foregroundStyle(Color.white)
                                    .padding(.horizontal, 8)
                                    .frame(height: 26)
                                    .background(Capsule().fill(StyleTheme.specimenInk.opacity(0.88)))
                                    .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.75))
                                }
                                .disabled(isImportingPhoto)
                                .accessibilityLabel("Import your own outfit or garment photo onto the model")
                            }

                            Button {
                                showFullScreen = true
                            } label: {
                                Image(systemName: "arrow.up.left.and.arrow.down.right")
                                    .font(.system(size: 10, weight: .semibold))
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

                    if let activePiece = activeCustomPiece {
                        fitZoneControlBar(for: activePiece)
                            .padding(.horizontal, 10)
                            .padding(.bottom, 10)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .aspectRatio(3.0 / 4.0, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(StyleTheme.border, lineWidth: 0.75)
            )

            Text(
                customPieces.isEmpty
                    ? "Tap photo to expand preview · Or import My Piece to try it on"
                    : "Drag or pinch your piece to fit · Tap zone pills to snap"
            )
            .font(.system(size: 11, weight: .regular))
            .foregroundStyle(StyleTheme.secondaryText)
            .multilineTextAlignment(.center)
        }
        .task(id: board.modelLookAssetName) {
            bodyAnchors = await GarmentCutoutService.detectModelBodyAnchors(forAssetName: board.modelLookAssetName)
        }
        .onAppear {
            syncSelectedPiece()
        }
        .onChange(of: customPieces.map(\.id)) { _, _ in
            syncSelectedPiece()
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self) {
                    onImportPhotoData?(data)
                }
                selectedPhotoItem = nil
            }
        }
        .sheet(isPresented: $showFullScreen) {
            ModelLookFullScreenSheet(
                title: title,
                board: board,
                customImageProvider: customImageProvider,
                modelPlacementProvider: modelPlacementProvider,
                onUpdateModelPlacement: onUpdateModelPlacement,
                onSelectFitZone: onSelectFitZone,
                onResetModelPlacement: onResetModelPlacement,
                onRemoveCustomPiece: onRemoveCustomPiece
            )
        }
    }

    private var activeCustomPiece: FlatLayPiece? {
        guard !customPieces.isEmpty else { return nil }
        if let selectedPieceID,
           let match = customPieces.first(where: { $0.id == selectedPieceID }) {
            return match
        }
        return customPieces.last
    }

    private func syncSelectedPiece() {
        if customPieces.isEmpty {
            selectedPieceID = nil
        } else if let selectedPieceID, customPieces.contains(where: { $0.id == selectedPieceID }) {
            return
        } else {
            selectedPieceID = customPieces.last?.id
        }
    }

    @ViewBuilder
    private func fitZoneControlBar(for piece: FlatLayPiece) -> some View {
        let customImage = piece.customImageFileName.flatMap { customImageProvider?($0) }
        let placement = modelPlacementProvider?(piece.id, customImage, bodyAnchors)
            ?? bodyAnchors.defaultPlacement(for: GarmentCutoutService.suggestedFitZone(for: customImage))

        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(ModelFitZone.allCases) { zone in
                    let isSelected = placement.zone == zone
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            onSelectFitZone?(zone, piece.id, bodyAnchors)
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: zone.symbolName)
                                .font(.system(size: 9.5, weight: .semibold))
                            Text(zone.rawValue)
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                        }
                        .foregroundStyle(isSelected ? StyleTheme.specimenInk : Color.white.opacity(0.92))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(isSelected ? Color.white : Color.white.opacity(0.12))
                        )
                    }
                    .buttonStyle(.plain)
                }

                if onResetModelPlacement != nil {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            onResetModelPlacement?(piece.id, customImage, bodyAnchors)
                        }
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Color.white.opacity(0.92))
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(Color.white.opacity(0.12)))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Reset personal piece position on model")
                }

                if let uuid = ModelTryOnCanvas.customPieceUUID(from: piece.id),
                   let onRemoveCustomPiece {
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            onRemoveCustomPiece(uuid)
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Color.white)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(StyleTheme.accentTerracotta.opacity(0.92)))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Remove \(piece.label) from outfit")
                }
            }
            .padding(4)
        }
        .background(Capsule().fill(StyleTheme.specimenInk.opacity(0.88)))
        .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.75))
    }
}

private struct ModelTryOnCanvas: View {
    let board: EditorialLookBoard
    let customPieces: [FlatLayPiece]
    let bodyAnchors: ModelBodyAnchors
    @Binding var selectedPieceID: String?
    var customImageProvider: ((String) -> UIImage?)? = nil
    var modelPlacementProvider: ((String, UIImage?, ModelBodyAnchors) -> ModelOverlayPlacement)? = nil
    var onUpdateModelPlacement: ((ModelOverlayPlacement, String) -> Void)? = nil
    var onRemoveCustomPiece: ((UUID) -> Void)? = nil
    var onBackgroundTap: (() -> Void)? = nil

    @State private var activeDragOffsets: [String: CGSize] = [:]
    @State private var activeMagnifications: [String: CGFloat] = [:]

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack {
                Color(hex: "#F2ECE0")

                Image(board.modelLookAssetName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onBackgroundTap?()
                    }

                ForEach(customPieces) { piece in
                    if let fileName = piece.customImageFileName,
                       let customImage = customImageProvider?(fileName) {
                        let basePlacement = resolvedPlacement(for: piece, image: customImage)
                        let activeDrag = activeDragOffsets[piece.id] ?? .zero
                        let activeMagnify = activeMagnifications[piece.id] ?? 1.0
                        let effectiveScale = min(max(basePlacement.scale * activeMagnify, 0.45), 2.2)
                        let isSelected = selectedPieceID == piece.id
                        let isInteracting = activeDrag != .zero || activeMagnify != 1.0

                        ZStack(alignment: .topTrailing) {
                            Image(uiImage: customImage)
                                .resizable()
                                .scaledToFit()
                                .frame(
                                    maxWidth: size.width * 0.37 * effectiveScale,
                                    maxHeight: size.height * 0.44 * effectiveScale
                                )
                                .shadow(color: Color.black.opacity(0.24), radius: 10, x: 0, y: 6)
                                .shadow(color: Color.black.opacity(0.08), radius: 2, x: 0, y: 1)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(
                                            style: StrokeStyle(lineWidth: isInteracting ? 1.1 : 0, dash: [4, 3])
                                        )
                                        .foregroundStyle(Color.white.opacity(0.85))
                                        .shadow(color: Color.black.opacity(0.35), radius: 2)
                                        .padding(-2)
                                )

                            if isSelected,
                               let uuid = Self.customPieceUUID(from: piece.id),
                               let onRemoveCustomPiece {
                                Button {
                                    onRemoveCustomPiece(uuid)
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 8.5, weight: .bold))
                                        .foregroundStyle(Color.white)
                                        .frame(width: 19, height: 19)
                                        .background(Circle().fill(StyleTheme.specimenInk.opacity(0.88)))
                                        .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 0.75))
                                }
                                .buttonStyle(.plain)
                                .offset(x: 4, y: -4)
                                .accessibilityLabel("Remove \(piece.label)")
                            }
                        }
                        .scaleEffect(isInteracting ? 1.03 : 1.0)
                        .position(
                            x: size.width * basePlacement.xRatio + activeDrag.width,
                            y: size.height * basePlacement.yRatio + activeDrag.height
                        )
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                selectedPieceID = piece.id
                            }
                        }
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    selectedPieceID = piece.id
                                    activeDragOffsets[piece.id] = value.translation
                                }
                                .onEnded { value in
                                    let current = resolvedPlacement(for: piece, image: customImage)
                                    let updated = ModelOverlayPlacement(
                                        xRatio: current.xRatio + (value.translation.width / max(size.width, 1)),
                                        yRatio: current.yRatio + (value.translation.height / max(size.height, 1)),
                                        scale: current.scale,
                                        zone: current.zone
                                    )
                                    activeDragOffsets[piece.id] = nil
                                    onUpdateModelPlacement?(updated, piece.id)
                                }
                        )
                        .simultaneousGesture(
                            MagnificationGesture()
                                .onChanged { value in
                                    selectedPieceID = piece.id
                                    activeMagnifications[piece.id] = value
                                }
                                .onEnded { value in
                                    let current = resolvedPlacement(for: piece, image: customImage)
                                    let updated = ModelOverlayPlacement(
                                        xRatio: current.xRatio,
                                        yRatio: current.yRatio,
                                        scale: current.scale * value,
                                        zone: current.zone
                                    )
                                    activeMagnifications[piece.id] = nil
                                    onUpdateModelPlacement?(updated, piece.id)
                                }
                        )
                        .animation(.spring(response: 0.28, dampingFraction: 0.8), value: isInteracting)
                    }
                }
            }
        }
    }

    private func resolvedPlacement(for piece: FlatLayPiece, image: UIImage) -> ModelOverlayPlacement {
        modelPlacementProvider?(piece.id, image, bodyAnchors)
            ?? bodyAnchors.defaultPlacement(for: GarmentCutoutService.suggestedFitZone(for: image))
    }

    static func customPieceUUID(from pieceID: String) -> UUID? {
        guard pieceID.hasPrefix("closet-") else { return nil }
        return UUID(uuidString: String(pieceID.dropFirst("closet-".count)))
    }
}

struct ModelLookFullScreenSheet: View {
    let title: String
    let board: EditorialLookBoard
    var customImageProvider: ((String) -> UIImage?)? = nil
    var modelPlacementProvider: ((String, UIImage?, ModelBodyAnchors) -> ModelOverlayPlacement)? = nil
    var onUpdateModelPlacement: ((ModelOverlayPlacement, String) -> Void)? = nil
    var onSelectFitZone: ((ModelFitZone, String, ModelBodyAnchors) -> Void)? = nil
    var onResetModelPlacement: ((String, UIImage?, ModelBodyAnchors) -> Void)? = nil
    var onRemoveCustomPiece: ((UUID) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var selectedPieceID: String?
    @State private var bodyAnchors: ModelBodyAnchors = .studioDefault

    private var customPieces: [FlatLayPiece] {
        board.pieces.filter { $0.customImageFileName != nil }
    }

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    ZStack(alignment: .bottom) {
                        ModelTryOnCanvas(
                            board: board,
                            customPieces: customPieces,
                            bodyAnchors: bodyAnchors,
                            selectedPieceID: $selectedPieceID,
                            customImageProvider: customImageProvider,
                            modelPlacementProvider: modelPlacementProvider,
                            onUpdateModelPlacement: onUpdateModelPlacement,
                            onRemoveCustomPiece: onRemoveCustomPiece
                        )
                    }
                    .aspectRatio(3.0 / 4.0, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(StyleTheme.border, lineWidth: 0.85)
                    )

                    if let activePiece = activeCustomPiece {
                        fullScreenZoneBar(for: activePiece)
                    }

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
            .task(id: board.modelLookAssetName) {
                bodyAnchors = await GarmentCutoutService.detectModelBodyAnchors(forAssetName: board.modelLookAssetName)
            }
            .onAppear {
                selectedPieceID = customPieces.last?.id
            }
        }
        .preferredColorScheme(.light)
    }

    private var activeCustomPiece: FlatLayPiece? {
        guard !customPieces.isEmpty else { return nil }
        if let selectedPieceID,
           let match = customPieces.first(where: { $0.id == selectedPieceID }) {
            return match
        }
        return customPieces.last
    }

    @ViewBuilder
    private func fullScreenZoneBar(for piece: FlatLayPiece) -> some View {
        let customImage = piece.customImageFileName.flatMap { customImageProvider?($0) }
        let placement = modelPlacementProvider?(piece.id, customImage, bodyAnchors)
            ?? bodyAnchors.defaultPlacement(for: GarmentCutoutService.suggestedFitZone(for: customImage))

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("PERSONAL PIECE FIT · \(piece.label.uppercased())")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(0.9)
                    .foregroundStyle(StyleTheme.secondaryText)

                Spacer()

                if let uuid = ModelTryOnCanvas.customPieceUUID(from: piece.id),
                   let onRemoveCustomPiece {
                    Button {
                        onRemoveCustomPiece(uuid)
                    } label: {
                        Label("Remove", systemImage: "xmark")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(StyleTheme.accentTerracotta)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 6) {
                ForEach(ModelFitZone.allCases) { zone in
                    let isSelected = placement.zone == zone
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            onSelectFitZone?(zone, piece.id, bodyAnchors)
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: zone.symbolName)
                                .font(.system(size: 10.5, weight: .semibold))
                            Text(zone.rawValue)
                                .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                        }
                        .foregroundStyle(isSelected ? Color.white : StyleTheme.specimenInk)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(isSelected ? StyleTheme.specimenInk : StyleTheme.cardBackground)
                        )
                        .overlay(
                            Capsule()
                                .stroke(StyleTheme.border, lineWidth: 0.75)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

#Preview("On Model - Parisian Trench") {
    let sample = StylePresets.defaults(for: .dailyOutfit)[1]
    ModelLookPreviewView(
        title: sample.title,
        board: EditorialLookBoard.board(for: sample, category: .dailyOutfit),
        onRestyle: {},
        onImportPhotoData: { _ in }
    )
    .padding(20)
    .background(StyleTheme.cardBackground)
    .preferredColorScheme(.light)
}

#Preview("Personal Piece on Model") {
    let sample = StylePresets.defaults(for: .dailyOutfit)[0]
    let base = EditorialLookBoard.board(for: sample, category: .dailyOutfit)
    let customPiece = FlatLayPiece(
        id: "closet-00000000-0000-0000-0000-000000000001",
        silhouette: .leatherJacket,
        label: "My Jacket",
        colorHex: "#1F2436",
        accentHex: "#EFE8DD",
        xRatio: 0.50,
        yRatio: 0.50,
        rotationDegrees: 0,
        scale: 1.0,
        customImageFileName: "preview_jacket"
    )
    let previewBoard = EditorialLookBoard(
        stylistNote: base.stylistNote,
        swatches: base.swatches,
        pieces: base.pieces + [customPiece],
        modelLookAssetName: base.modelLookAssetName
    )
    ModelLookPreviewView(
        title: sample.title,
        board: previewBoard,
        customImageProvider: { _ in UIImage(named: "garment_leather_jacket") },
        onRestyle: {},
        onImportPhotoData: { _ in },
        onRemoveCustomPiece: { _ in }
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
