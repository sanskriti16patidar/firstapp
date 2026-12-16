//
//  TripleSpinRunwayView.swift
//  StyleSpinner
//
//  Triple-Ring Concentric Runway Roulette that spins Daily Outfit, Vibe, and Color Palette
//  simultaneously into a complete Lookbook combo with shareable editorial poster export.
//

import SwiftUI

struct TripleSpinRunwayView: View {
    @Bindable var store: StyleStore
    @Environment(\.dismiss) private var dismiss

    @State private var outfitRotation: Double = 0
    @State private var vibeRotation: Double = 0
    @State private var paletteRotation: Double = 0

    @State private var isTripleSpinning: Bool = false
    @State private var lockedLook: SavedLook?
    @State private var renderedPosterImage: Image?
    @State private var localBurstID: UUID?

    private var outfitOptions: [StyleOption] {
        store.activeOptions(for: .dailyOutfit)
    }

    private var vibeOptions: [StyleOption] {
        store.activeOptions(for: .vibe)
    }

    private var paletteOptions: [StyleOption] {
        store.activeOptions(for: .colorPalette)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                StyleTheme.background
                    .ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        headerBanner
                        concentricRingsWheel
                        comboSummaryCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }

                ConfettiCannonView(burstID: localBurstID)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(StyleTheme.primaryText)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    if let look = lockedLook, let poster = renderedPosterImage {
                        ShareLink(
                            item: poster,
                            preview: SharePreview(
                                "\(look.outfit) • \(look.vibe)",
                                image: poster
                            )
                        ) {
                            Label("Share Poster", systemImage: "square.and.arrow.up")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(StyleTheme.primaryText)
                        }
                    }
                }
            }
            .onAppear {
                if lockedLook == nil {
                    lockedLook = store.currentTripleCombo
                    refreshPosterIfNeeded()
                }
            }
        }
    }

    // MARK: - Subviews

    private var headerBanner: some View {
        VStack(spacing: 4) {
            Text("TRIPLE-RING ROULETTE")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(1.6)
                .foregroundStyle(StyleTheme.accentTerracotta)

            Text("Full Lookbook Studio")
                .font(.system(size: 26, weight: .semibold, design: .serif))
                .foregroundStyle(StyleTheme.primaryText)

            Text("Spins Outfit, Vibe & Color Palette at once")
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(StyleTheme.secondaryText)
        }
    }

    private var concentricRingsWheel: some View {
        ZStack(alignment: .top) {
            ZStack {
                // Outer Ring: Daily Outfit (CW)
                ringLayer(options: outfitOptions, diameter: 312, labelRadiusRatio: 0.84, fontSize: 10.5)
                    .rotationEffect(.degrees(outfitRotation))

                // Middle Ring: Vibe (CCW)
                ringLayer(options: vibeOptions, diameter: 224, labelRadiusRatio: 0.77, fontSize: 9.5)
                    .overlay(Circle().stroke(StyleTheme.background, lineWidth: 3))
                    .rotationEffect(.degrees(vibeRotation))

                // Inner Ring: Color Palette (CW)
                ringLayer(options: paletteOptions, diameter: 142, labelRadiusRatio: 0.68, fontSize: 8.5)
                    .overlay(Circle().stroke(StyleTheme.background, lineWidth: 3))
                    .rotationEffect(.degrees(paletteRotation))

                // Center Triple Spin Hub
                Button {
                    launchTripleSpin()
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: isTripleSpinning ? "sparkles" : "wand.and.stars")
                            .font(.system(size: 14, weight: .bold))
                        Text(isTripleSpinning ? "MIXING" : "TRIPLE\nSPIN")
                            .font(.system(size: 9.5, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .tracking(0.6)
                    }
                    .foregroundStyle(StyleTheme.primaryText)
                    .frame(width: 68, height: 68)
                    .background(Circle().fill(StyleTheme.cardBackground))
                    .overlay(Circle().stroke(StyleTheme.background, lineWidth: 3))
                    .shadow(color: Color.black.opacity(0.16), radius: 8, x: 0, y: 4)
                    .scaleEffect(isTripleSpinning ? 0.93 : 1.0)
                }
                .buttonStyle(.plain)
                .disabled(isTripleSpinning)
            }
            .padding(.top, 14)

            // Fixed 12 o'clock pointer
            VStack(spacing: -3) {
                Circle()
                    .fill(StyleTheme.accentTerracotta)
                    .frame(width: 10, height: 10)
                    .overlay(Circle().stroke(StyleTheme.cardBackground, lineWidth: 1.5))
                WheelPointerShape()
                    .fill(StyleTheme.accentTerracotta)
                    .frame(width: 22, height: 22)
                    .overlay(WheelPointerShape().stroke(StyleTheme.cardBackground, lineWidth: 1.5))
            }
            .shadow(color: Color.black.opacity(0.18), radius: 4, x: 0, y: 2)
        }
        .frame(height: 332)
    }

    private func ringLayer(
        options: [StyleOption],
        diameter: CGFloat,
        labelRadiusRatio: CGFloat,
        fontSize: CGFloat
    ) -> some View {
        let count = max(options.count, 1)
        let sliceDegrees = 360.0 / Double(count)
        let radius = diameter / 2

        return ZStack {
            ForEach(Array(options.enumerated()), id: \.element.id) { index, option in
                let start = Angle.degrees(-90 + Double(index) * sliceDegrees)
                let end = Angle.degrees(-90 + Double(index + 1) * sliceDegrees)
                let midAngle = -90.0 + (Double(index) + 0.5) * sliceDegrees
                let normalizedMid = (midAngle.truncatingRemainder(dividingBy: 360) + 360)
                    .truncatingRemainder(dividingBy: 360)
                let flip = normalizedMid > 90 && normalizedMid < 270
                let appearance = StyleTheme.sliceAppearance(at: index, totalCount: count)

                WheelSliceShape(startAngle: start, endAngle: end)
                    .fill(appearance.fill)
                    .overlay(
                        WheelSliceShape(startAngle: start, endAngle: end)
                            .stroke(StyleTheme.background, lineWidth: 1.75)
                    )

                Text(option.title)
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundStyle(appearance.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: radius * 0.45)
                    .rotationEffect(.degrees(flip ? 180 : 0))
                    .offset(x: radius * labelRadiusRatio)
                    .rotationEffect(.degrees(midAngle))
            }
        }
        .frame(width: diameter, height: diameter)
        .clipShape(Circle())
        .overlay(Circle().stroke(StyleTheme.background, lineWidth: 3))
        .shadow(color: Color.black.opacity(0.07), radius: 8, x: 0, y: 4)
    }

    private var comboSummaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let look = lockedLook {
                HStack {
                    Text("RUNWAY FORMULA")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .tracking(1.6)
                        .foregroundStyle(StyleTheme.accentTerracotta)

                    Spacer()

                    Text("\(look.matchScore)% Synergy")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(StyleTheme.primaryText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(StyleTheme.tagBackground))
                }

                VStack(alignment: .leading, spacing: 8) {
                    comboRow(badge: "OUTFIT", value: look.outfit, color: Color(hex: "#E0533C"))
                    comboRow(badge: "VIBE", value: look.vibe, color: Color(hex: "#3E6FE3"))
                    comboRow(badge: "PALETTE", value: look.palette, color: Color(hex: "#4EA374"))
                }

                HStack(spacing: 10) {
                    Button {
                        store.saveLook(look)
                    } label: {
                        let saved = store.isLookSaved(look)
                        Label(
                            saved ? "Saved to Closet" : "Save Look",
                            systemImage: saved ? "heart.fill" : "heart"
                        )
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(saved ? StyleTheme.accentTerracotta : StyleTheme.cardBackground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(saved ? StyleTheme.tagBackground : StyleTheme.primaryText)
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        launchTripleSpin()
                    } label: {
                        Label("Spin Again", systemImage: "arrow.triangle.2.circlepath")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(StyleTheme.primaryText)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Capsule().fill(StyleTheme.tagBackground))
                    }
                    .buttonStyle(.plain)
                    .disabled(isTripleSpinning)
                }
            } else {
                VStack(spacing: 12) {
                    Text("Ready to mix all 3 rings?")
                        .font(.system(size: 18, weight: .semibold, design: .serif))
                        .foregroundStyle(StyleTheme.primaryText)

                    Button {
                        launchTripleSpin()
                    } label: {
                        Label("Launch Triple Spin", systemImage: "wand.and.stars")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(StyleTheme.cardBackground)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Capsule().fill(StyleTheme.primaryText))
                    }
                    .buttonStyle(.plain)
                    .disabled(isTripleSpinning)
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(StyleTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }

    private func comboRow(badge: String, value: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 9, height: 9)

            Text(badge)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(1.0)
                .foregroundStyle(StyleTheme.secondaryText)
                .frame(width: 62, alignment: .leading)

            Text(value)
                .font(.system(size: 16, weight: .semibold, design: .serif))
                .foregroundStyle(StyleTheme.primaryText)

            Spacer()
        }
    }

    // MARK: - Triple Spin Execution & Poster Render

    private func launchTripleSpin() {
        guard !isTripleSpinning else { return }
        guard outfitOptions.count >= 2, vibeOptions.count >= 2, paletteOptions.count >= 2 else { return }

        isTripleSpinning = true
        store.triggerImpact(style: .heavy)

        let targetOutfit = StyleStore.nextSpinTargetAngle(
            from: outfitRotation,
            sliceCount: outfitOptions.count,
            direction: 1.0,
            extraFullSpins: 2
        )
        let targetVibe = StyleStore.nextSpinTargetAngle(
            from: vibeRotation,
            sliceCount: vibeOptions.count,
            direction: -1.0,
            extraFullSpins: 3
        )
        let targetPalette = StyleStore.nextSpinTargetAngle(
            from: paletteRotation,
            sliceCount: paletteOptions.count,
            direction: 1.0,
            extraFullSpins: 4
        )

        withAnimation(.easeOut(duration: 3.2)) {
            outfitRotation = targetOutfit
        }
        withAnimation(.easeOut(duration: 3.6)) {
            vibeRotation = targetVibe
        }
        withAnimation(.easeOut(duration: 4.0)) {
            paletteRotation = targetPalette
        }

        Task { @MainActor in
            for step in 0..<24 {
                try? await Task.sleep(for: .milliseconds(150))
                if store.isSoundEnabled {
                    SoundEngine.shared.playTick(intensity: max(0.3, 0.9 - Double(step) * 0.025))
                }
                if step % 2 == 0 {
                    store.triggerImpact(style: .light, intensity: 0.55)
                }
            }

            try? await Task.sleep(for: .milliseconds(450))

            let oIndex = StyleStore.winningSliceIndex(forRotation: targetOutfit, sliceCount: outfitOptions.count)
            let vIndex = StyleStore.winningSliceIndex(forRotation: targetVibe, sliceCount: vibeOptions.count)
            let pIndex = StyleStore.winningSliceIndex(forRotation: targetPalette, sliceCount: paletteOptions.count)

            let outfit = outfitOptions[oIndex]
            let vibe = vibeOptions[vIndex]
            let palette = paletteOptions[pIndex]

            let tags = Array((outfit.tags.prefix(1) + vibe.tags.prefix(1) + palette.tags.prefix(1)))
            let score = StyleStore.compatibilityScore(outfit: outfit.title, vibe: vibe.title, palette: palette.title)

            let newLook = SavedLook(
                outfit: outfit.title,
                vibe: vibe.title,
                palette: palette.title,
                tags: tags,
                matchScore: score
            )

            lockedLook = newLook
            isTripleSpinning = false
            localBurstID = UUID()
            store.applyTripleResult(outfit: outfit, vibe: vibe, palette: palette)
            refreshPosterIfNeeded()
        }
    }

    @MainActor
    private func refreshPosterIfNeeded() {
        guard let look = lockedLook else { return }
        let posterView = LookbookPosterView(look: look)
        let renderer = ImageRenderer(content: posterView)
        renderer.scale = 3.0
        if let uiImage = renderer.uiImage {
            renderedPosterImage = Image(uiImage: uiImage)
        }
    }
}

/// Editorial magazine-style poster exported via ShareLink.
struct LookbookPosterView: View {
    let look: SavedLook

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("STYLESPINNER LOOKBOOK")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .tracking(2.0)
                    .foregroundStyle(Color(hex: "#E0533C"))
                Spacer()
                Text(look.createdAt.formatted(.dateTime.month(.abbreviated).day().year()))
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color(hex: "#6E6862"))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(look.outfit)
                    .font(.system(size: 30, weight: .semibold, design: .serif))
                    .foregroundStyle(Color(hex: "#1F2436"))

                Text("× \(look.vibe)")
                    .font(.system(size: 20, weight: .medium, design: .serif))
                    .foregroundStyle(Color(hex: "#6E6862"))

                Text("in \(look.palette)")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color(hex: "#3E6FE3"))
            }

            HStack(spacing: 8) {
                ForEach(look.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(hex: "#1F2436"))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color(hex: "#F3EFE8")))
                }
                Spacer()
                Text("\(look.matchScore)% Match")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "#FFFFFF"))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color(hex: "#1F2436")))
            }
        }
        .padding(24)
        .frame(width: 360)
        .background(Color(hex: "#FBF5EC"))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color(hex: "#EFE8DD"), lineWidth: 2)
        )
    }
}
