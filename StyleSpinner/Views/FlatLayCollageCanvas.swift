//
//  FlatLayCollageCanvas.swift
//  StyleSpinner
//
//  Indyx-inspired interactive flat-lay collage board where each garment cutout
//  can be dragged, layered, and reset on a warm editorial studio canvas.
//

import SwiftUI

struct FlatLayCollageCanvas: View {
    let board: EditorialLookBoard
    let boardID: UUID

    @State private var dragOffsets: [String: CGSize] = [:]
    @State private var activeDragOffsets: [String: CGSize] = [:]
    @State private var pieceOrder: [String] = []
    @State private var showLabels: Bool = true

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { proxy in
                let size = proxy.size

                ZStack {
                    // Subtle warm studio grid canvas
                    studioBackdrop

                    // Draggable flat-lay garment cutouts
                    ForEach(orderedPieces) { piece in
                        let stored = dragOffsets[piece.id] ?? .zero
                        let active = activeDragOffsets[piece.id] ?? .zero
                        let isDragging = active != .zero

                        FlatLayGarmentView(
                            silhouette: piece.silhouette,
                            fillColor: Color(hex: piece.colorHex),
                            accentColor: Color(hex: piece.accentHex),
                            showLabel: showLabels,
                            label: piece.label
                        )
                        .scaleEffect(piece.scale * (isDragging ? 1.07 : 1.0))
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

                    // Top-left color swatches + top-right micro controls (clear of lower garment labels)
                    VStack {
                        HStack {
                            HStack(spacing: 5) {
                                ForEach(board.swatches, id: \.self) { hex in
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 11, height: 11)
                                        .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                                        .shadow(color: Color.black.opacity(0.08), radius: 2, x: 0, y: 1)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(StyleTheme.cardBackground.opacity(0.92)))

                            Spacer()

                            HStack(spacing: 6) {
                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        showLabels.toggle()
                                    }
                                } label: {
                                    Image(systemName: showLabels ? "tag.fill" : "tag")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(StyleTheme.primaryText)
                                        .frame(width: 26, height: 26)
                                        .background(Circle().fill(StyleTheme.cardBackground.opacity(0.92)))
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
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(StyleTheme.primaryText)
                                            .frame(width: 26, height: 26)
                                            .background(Circle().fill(StyleTheme.cardBackground.opacity(0.92)))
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
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(StyleTheme.border, lineWidth: 1)
                )
            }
            .frame(height: 256)

            Text("Drag pieces to style your flat-lay board")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(StyleTheme.secondaryText)
        }
        .onChange(of: boardID) { _, _ in
            dragOffsets = [:]
            activeDragOffsets = [:]
            pieceOrder = board.pieces.map(\.id)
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

    private var studioBackdrop: some View {
        ZStack {
            StyleTheme.background

            // Subtle architectural dot grid like a digital styling moodboard
            Canvas { context, size in
                let step: CGFloat = 20
                let dotColor = StyleTheme.secondaryText.opacity(0.14)
                var x: CGFloat = 14
                while x < size.width - 10 {
                    var y: CGFloat = 14
                    while y < size.height - 10 {
                        let rect = CGRect(x: x, y: y, width: 1.5, height: 1.5)
                        context.fill(Path(ellipseIn: rect), with: .color(dotColor))
                        y += step
                    }
                    x += step
                }
            }
        }
    }
}
