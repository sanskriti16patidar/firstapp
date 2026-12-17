//
//  FlatLayCollageCanvas.swift
//  StyleSpinner
//
//  Indyx-inspired interactive flat-lay collage board where studio garment cutouts
//  and Vision background-lifted user wardrobe photos can be dragged, restyled, and reset.
//

import PhotosUI
import SwiftUI
import UIKit

struct FlatLayCollageCanvas: View {
    let board: EditorialLookBoard
    let boardID: UUID
    var isImportingPhoto: Bool = false
    var customImageProvider: ((String) -> UIImage?)? = nil
    var onRestyle: (() -> Void)? = nil
    var onImportPhotoData: ((Data) -> Void)? = nil
    var onRemoveCustomPiece: ((UUID) -> Void)? = nil

    @State private var dragOffsets: [String: CGSize] = [:]
    @State private var activeDragOffsets: [String: CGSize] = [:]
    @State private var pieceOrder: [String] = []
    @State private var showLabels: Bool = true
    @State private var selectedPhotoItem: PhotosPickerItem?

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { proxy in
                let size = proxy.size

                ZStack {
                    // Subtle warm studio paper canvas
                    studioBackdrop

                    // Draggable flat-lay garment cutouts
                    ForEach(orderedPieces) { piece in
                        let stored = dragOffsets[piece.id] ?? .zero
                        let active = activeDragOffsets[piece.id] ?? .zero
                        let isDragging = active != .zero
                        let customImage = piece.customImageFileName.flatMap { customImageProvider?($0) }
                        let customUUID = customPieceUUID(from: piece.id)

                        FlatLayGarmentView(
                            silhouette: piece.silhouette,
                            customImage: customImage,
                            showLabel: showLabels,
                            label: piece.label,
                            onRemove: customUUID.flatMap { uuid in
                                onRemoveCustomPiece.map { handler in { handler(uuid) } }
                            }
                        )
                        .scaleEffect(piece.scale * 1.08 * (isDragging ? 1.08 : 1.0))
                        .rotationEffect(.degrees(piece.rotationDegrees))
                        .position(
                            x: size.width * piece.xRatio + stored.width + active.width,
                            y: size.height * piece.yRatio + stored.height + active.height
                        )
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    bringToFront(piece.id)
                                    activeDragOffsets[piece.id] = value.translation
                                }
                                .onEnded { value in
                                    let current = dragOffsets[piece.id] ?? .zero
                                    dragOffsets[piece.id] = CGSize(
                                        width: current.width + value.translation.width,
                                        height: current.height + value.translation.height
                                    )
                                    activeDragOffsets[piece.id] = .zero
                                }
                        )
                        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: isDragging)
                    }

                    // Top-left swatches + top-right Cosmos micro controls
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

                                Text("\(board.pieces.count) PCS")
                                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                    .tracking(0.6)
                                    .foregroundStyle(StyleTheme.primaryText.opacity(0.85))
                            }
                            .padding(.horizontal, 9)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(StyleTheme.specimenInk.opacity(0.86)))
                            .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 0.75))

                            Spacer()

                            HStack(spacing: 6) {
                                if let onRestyle {
                                    Button {
                                        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                                            dragOffsets = [:]
                                            onRestyle()
                                        }
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: "wand.and.stars")
                                                .font(.system(size: 10.5, weight: .medium))
                                            Text("Restyle")
                                                .font(.system(size: 10.5, weight: .medium))
                                        }
                                        .foregroundStyle(StyleTheme.primaryText)
                                        .padding(.horizontal, 9)
                                        .frame(height: 26)
                                        .background(Capsule().fill(StyleTheme.specimenInk.opacity(0.86)))
                                        .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 0.75))
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Restyle outfit pairing")
                                }

                                if onImportPhotoData != nil {
                                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                        HStack(spacing: 4) {
                                            if isImportingPhoto {
                                                ProgressView()
                                                    .scaleEffect(0.65)
                                                    .tint(StyleTheme.primaryText)
                                            } else {
                                                Image(systemName: "photo.badge.plus")
                                                    .font(.system(size: 10.5, weight: .medium))
                                            }
                                            Text(isImportingPhoto ? "Cutting..." : "My Piece")
                                                .font(.system(size: 10.5, weight: .medium))
                                        }
                                        .foregroundStyle(StyleTheme.primaryText)
                                        .padding(.horizontal, 9)
                                        .frame(height: 26)
                                        .background(Capsule().fill(StyleTheme.specimenInk.opacity(0.86)))
                                        .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 0.75))
                                    }
                                    .disabled(isImportingPhoto)
                                    .accessibilityLabel("Import your own clothing photo onto the flat-lay")
                                }

                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        showLabels.toggle()
                                    }
                                } label: {
                                    Image(systemName: showLabels ? "tag.fill" : "tag")
                                        .font(.system(size: 10.5, weight: .medium))
                                        .foregroundStyle(StyleTheme.primaryText)
                                        .frame(width: 26, height: 26)
                                        .background(Circle().fill(StyleTheme.specimenInk.opacity(0.86)))
                                        .overlay(Circle().stroke(Color.white.opacity(0.14), lineWidth: 0.75))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Toggle garment labels")

                                if !dragOffsets.isEmpty {
                                    Button {
                                        withAnimation(.spring(response: 0.42, dampingFraction: 0.8)) {
                                            dragOffsets = [:]
                                            pieceOrder = board.pieces.map(\.id)
                                        }
                                    } label: {
                                        Image(systemName: "arrow.uturn.backward")
                                            .font(.system(size: 10.5, weight: .medium))
                                            .foregroundStyle(StyleTheme.primaryText)
                                            .frame(width: 26, height: 26)
                                            .background(Circle().fill(StyleTheme.specimenInk.opacity(0.86)))
                                            .overlay(Circle().stroke(Color.white.opacity(0.14), lineWidth: 0.75))
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Reset collage layout")
                                }
                            }
                        }
                        .padding(10)

                        Spacer()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(StyleTheme.border, lineWidth: 0.75)
                )
            }
            .frame(height: 300)

            Text("Drag elements to arrange · Restyle for another pairing or import My Piece")
                .font(.system(size: 11, weight: .regular))
                .foregroundStyle(StyleTheme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .onChange(of: boardID) { _, _ in
            dragOffsets = [:]
            activeDragOffsets = [:]
            pieceOrder = board.pieces.map(\.id)
        }
        .onChange(of: board.pieces.map(\.id)) { _, newIDs in
            let currentSet = Set(pieceOrder)
            for id in newIDs where !currentSet.contains(id) {
                pieceOrder.append(id)
            }
            let validSet = Set(newIDs)
            pieceOrder.removeAll { !validSet.contains($0) }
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
        .onAppear {
            pieceOrder = board.pieces.map(\.id)
        }
    }

    private var orderedPieces: [FlatLayPiece] {
        let lookup = Dictionary(uniqueKeysWithValues: board.pieces.map { ($0.id, $0) })
        let ordered = pieceOrder.compactMap { lookup[$0] }
        return ordered.count == board.pieces.count ? ordered : board.pieces
    }

    private func bringToFront(_ id: String) {
        if pieceOrder.isEmpty {
            pieceOrder = board.pieces.map(\.id)
        }
        if let idx = pieceOrder.firstIndex(of: id), idx != pieceOrder.count - 1 {
            pieceOrder.remove(at: idx)
            pieceOrder.append(id)
        }
    }

    private func customPieceUUID(from pieceID: String) -> UUID? {
        guard pieceID.hasPrefix("closet-") else { return nil }
        return UUID(uuidString: String(pieceID.dropFirst("closet-".count)))
    }

    private var studioBackdrop: some View {
        ZStack {
            // Softbox studio lighting gradient over Warm Alabaster specimen mat
            RadialGradient(
                colors: [
                    Color(hex: "#FAF8F4"),
                    StyleTheme.specimenMat,
                    Color(hex: "#E8E2D7")
                ],
                center: .center,
                startRadius: 24,
                endRadius: 240
            )

            // Subtle architectural dot grid & studio corner registration marks
            Canvas { context, size in
                let step: CGFloat = 22
                let dotColor = StyleTheme.specimenInk.opacity(0.11)
                var x: CGFloat = 16
                while x < size.width - 10 {
                    var y: CGFloat = 16
                    while y < size.height - 10 {
                        let rect = CGRect(x: x, y: y, width: 1.5, height: 1.5)
                        context.fill(Path(ellipseIn: rect), with: .color(dotColor))
                        y += step
                    }
                    x += step
                }

                // Bottom architectural corner brackets
                let bracketColor = StyleTheme.specimenInk.opacity(0.22)
                let margin: CGFloat = 14
                let len: CGFloat = 10

                var bl = Path()
                bl.move(to: CGPoint(x: margin, y: size.height - margin - len))
                bl.addLine(to: CGPoint(x: margin, y: size.height - margin))
                bl.addLine(to: CGPoint(x: margin + len, y: size.height - margin))
                context.stroke(bl, with: .color(bracketColor), lineWidth: 1.0)

                var br = Path()
                br.move(to: CGPoint(x: size.width - margin - len, y: size.height - margin))
                br.addLine(to: CGPoint(x: size.width - margin, y: size.height - margin))
                br.addLine(to: CGPoint(x: size.width - margin, y: size.height - margin - len))
                context.stroke(br, with: .color(bracketColor), lineWidth: 1.0)
            }
        }
    }
}
