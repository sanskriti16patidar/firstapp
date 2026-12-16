//
//  FlatLayGarmentView.swift
//  StyleSpinner
//
//  Crisp vector flat-lay garment cutouts inspired by Indyx's background-removed
//  wardrobe imagery, complete with editorial stitching details and cutout shadow.
//

import SwiftUI

struct FlatLayGarmentView: View {
    let silhouette: GarmentSilhouette
    let fillColor: Color
    let accentColor: Color
    let showLabel: Bool
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            garmentArtwork
                .padding(5)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.white.opacity(0.001))
                )
                .shadow(color: Color.black.opacity(0.14), radius: 6, x: 0, y: 4)

            if showLabel {
                Text(label)
                    .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2.5)
                    .background(
                        Capsule()
                            .fill(StyleTheme.cardBackground.opacity(0.92))
                    )
                    .overlay(
                        Capsule()
                            .stroke(StyleTheme.border, lineWidth: 0.75)
                    )
            }
        }
    }

    @ViewBuilder
    private var garmentArtwork: some View {
        switch silhouette {
        case .blazer:
            BlazerArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 78, height: 84)
        case .knitSweater:
            KnitSweaterArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 80, height: 76)
        case .buttonShirt:
            ButtonShirtArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 76, height: 80)
        case .tee:
            TeeArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 74, height: 72)
        case .trousers:
            TrousersArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 68, height: 96)
        case .denim:
            DenimArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 68, height: 96)
        case .skirt:
            SkirtArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 66, height: 86)
        case .loafers:
            LoafersArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 64, height: 42)
        case .sneakers:
            SneakersArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 68, height: 40)
        case .toteBag:
            ToteBagArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 56, height: 64)
        case .sunglasses:
            SunglassesArtwork(fill: fillColor, accent: accentColor)
                .frame(width: 60, height: 24)
        }
    }
}

// MARK: - Individual Garment Vector Artworks

private struct BlazerArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        ZStack {
            BlazerShape()
                .fill(fill)
            BlazerShape()
                .stroke(Color.white, lineWidth: 2)

            // Lapel & button details
            VStack(spacing: 7) {
                Path { p in
                    p.move(to: CGPoint(x: 28, y: 12))
                    p.addLine(to: CGPoint(x: 39, y: 38))
                    p.addLine(to: CGPoint(x: 50, y: 12))
                }
                .stroke(accent.opacity(0.9), lineWidth: 1.6)

                Circle()
                    .fill(accent)
                    .frame(width: 4.5, height: 4.5)
                Circle()
                    .fill(accent)
                    .frame(width: 4.5, height: 4.5)
                Spacer()
            }
        }
    }
}

private struct BlazerShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.34, y: h * 0.08))
        p.addLine(to: CGPoint(x: w * 0.66, y: h * 0.08))
        p.addLine(to: CGPoint(x: w * 0.94, y: h * 0.24))
        p.addLine(to: CGPoint(x: w * 0.98, y: h * 0.72))
        p.addLine(to: CGPoint(x: w * 0.84, y: h * 0.74))
        p.addLine(to: CGPoint(x: w * 0.78, y: h * 0.36))
        p.addLine(to: CGPoint(x: w * 0.77, y: h * 0.95))
        p.addLine(to: CGPoint(x: w * 0.23, y: h * 0.95))
        p.addLine(to: CGPoint(x: w * 0.22, y: h * 0.36))
        p.addLine(to: CGPoint(x: w * 0.16, y: h * 0.74))
        p.addLine(to: CGPoint(x: w * 0.02, y: h * 0.72))
        p.addLine(to: CGPoint(x: w * 0.06, y: h * 0.24))
        p.closeSubpath()
        return p
    }
}

private struct KnitSweaterArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        ZStack {
            SweaterShape()
                .fill(fill)
            SweaterShape()
                .stroke(Color.white, lineWidth: 2)

            // Ribbed collar & hem lines
            VStack {
                Capsule()
                    .stroke(accent.opacity(0.85), lineWidth: 2)
                    .frame(width: 22, height: 8)
                    .padding(.top, 7)
                Spacer()
                Rectangle()
                    .fill(accent.opacity(0.35))
                    .frame(width: 44, height: 5)
                    .padding(.bottom, 6)
            }
        }
    }
}

private struct SweaterShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.34, y: h * 0.10))
        p.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.10), control: CGPoint(x: w * 0.50, y: h * 0.19))
        p.addLine(to: CGPoint(x: w * 0.94, y: h * 0.26))
        p.addLine(to: CGPoint(x: w * 0.98, y: h * 0.72))
        p.addLine(to: CGPoint(x: w * 0.84, y: h * 0.75))
        p.addLine(to: CGPoint(x: w * 0.78, y: h * 0.40))
        p.addLine(to: CGPoint(x: w * 0.77, y: h * 0.93))
        p.addLine(to: CGPoint(x: w * 0.23, y: h * 0.93))
        p.addLine(to: CGPoint(x: w * 0.22, y: h * 0.40))
        p.addLine(to: CGPoint(x: w * 0.16, y: h * 0.75))
        p.addLine(to: CGPoint(x: w * 0.02, y: h * 0.72))
        p.addLine(to: CGPoint(x: w * 0.06, y: h * 0.26))
        p.closeSubpath()
        return p
    }
}

private struct ButtonShirtArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        ZStack {
            BlazerShape()
                .fill(fill)
            BlazerShape()
                .stroke(Color.white, lineWidth: 2)

            VStack(spacing: 8) {
                Path { p in
                    p.move(to: CGPoint(x: 28, y: 8))
                    p.addLine(to: CGPoint(x: 38, y: 18))
                    p.addLine(to: CGPoint(x: 48, y: 8))
                }
                .stroke(accent.opacity(0.9), lineWidth: 1.5)

                ForEach(0..<4, id: \.self) { _ in
                    Circle()
                        .fill(accent.opacity(0.85))
                        .frame(width: 3.5, height: 3.5)
                }
                Spacer()
            }
        }
    }
}

private struct TeeArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        ZStack {
            TeeShape()
                .fill(fill)
            TeeShape()
                .stroke(accent.opacity(0.25), lineWidth: 1.5)

            Capsule()
                .stroke(accent.opacity(0.45), lineWidth: 1.5)
                .frame(width: 22, height: 7)
                .offset(y: -26)
        }
    }
}

private struct TeeShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.34, y: h * 0.08))
        p.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.08), control: CGPoint(x: w * 0.50, y: h * 0.18))
        p.addLine(to: CGPoint(x: w * 0.96, y: h * 0.24))
        p.addLine(to: CGPoint(x: w * 0.88, y: h * 0.44))
        p.addLine(to: CGPoint(x: w * 0.76, y: h * 0.38))
        p.addLine(to: CGPoint(x: w * 0.76, y: h * 0.94))
        p.addLine(to: CGPoint(x: w * 0.24, y: h * 0.94))
        p.addLine(to: CGPoint(x: w * 0.24, y: h * 0.38))
        p.addLine(to: CGPoint(x: w * 0.12, y: h * 0.44))
        p.addLine(to: CGPoint(x: w * 0.04, y: h * 0.24))
        p.closeSubpath()
        return p
    }
}

private struct TrousersArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        ZStack {
            PantsShape()
                .fill(fill)
            PantsShape()
                .stroke(Color.white, lineWidth: 2)

            // Waistband + center pleats
            VStack(spacing: 4) {
                Rectangle()
                    .fill(accent.opacity(0.4))
                    .frame(width: 34, height: 5)
                    .padding(.top, 8)
                HStack(spacing: 14) {
                    Rectangle().fill(accent.opacity(0.35)).frame(width: 1, height: 26)
                    Rectangle().fill(accent.opacity(0.35)).frame(width: 1, height: 26)
                }
                Spacer()
            }
        }
    }
}

private struct DenimArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        ZStack {
            PantsShape()
                .fill(fill)
            PantsShape()
                .stroke(Color.white, lineWidth: 2)

            // Classic denim waistband + contrast stitch pockets
            VStack(spacing: 4) {
                Rectangle()
                    .fill(accent.opacity(0.45))
                    .frame(width: 34, height: 5)
                    .padding(.top, 8)
                HStack(spacing: 16) {
                    Circle().stroke(accent.opacity(0.75), lineWidth: 1.2).frame(width: 10, height: 10)
                    Circle().stroke(accent.opacity(0.75), lineWidth: 1.2).frame(width: 10, height: 10)
                }
                Spacer()
            }
        }
    }
}

private struct PantsShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.22, y: h * 0.06))
        p.addLine(to: CGPoint(x: w * 0.78, y: h * 0.06))
        p.addLine(to: CGPoint(x: w * 0.90, y: h * 0.95))
        p.addLine(to: CGPoint(x: w * 0.57, y: h * 0.95))
        p.addLine(to: CGPoint(x: w * 0.50, y: h * 0.36))
        p.addLine(to: CGPoint(x: w * 0.43, y: h * 0.95))
        p.addLine(to: CGPoint(x: w * 0.10, y: h * 0.95))
        p.closeSubpath()
        return p
    }
}

private struct SkirtArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        ZStack {
            SkirtShape()
                .fill(fill)
            SkirtShape()
                .stroke(Color.white, lineWidth: 2)

            VStack {
                Rectangle()
                    .fill(accent.opacity(0.35))
                    .frame(width: 30, height: 5)
                    .padding(.top, 7)
                Spacer()
            }
        }
    }
}

private struct SkirtShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.26, y: h * 0.06))
        p.addLine(to: CGPoint(x: w * 0.74, y: h * 0.06))
        p.addQuadCurve(to: CGPoint(x: w * 0.92, y: h * 0.94), control: CGPoint(x: w * 0.86, y: h * 0.48))
        p.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.94), control: CGPoint(x: w * 0.50, y: h * 0.98))
        p.addQuadCurve(to: CGPoint(x: w * 0.26, y: h * 0.06), control: CGPoint(x: w * 0.14, y: h * 0.48))
        p.closeSubpath()
        return p
    }
}

private struct LoafersArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        HStack(spacing: 6) {
            singleLoafer
            singleLoafer.scaleEffect(x: -1, y: 1)
        }
    }

    private var singleLoafer: some View {
        ZStack {
            Capsule()
                .fill(fill)
                .frame(width: 24, height: 36)
                .overlay(Capsule().stroke(Color.white, lineWidth: 1.5))

            RoundedRectangle(cornerRadius: 3)
                .fill(accent.opacity(0.85))
                .frame(width: 14, height: 4)
                .offset(y: -4)
        }
    }
}

private struct SneakersArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(fill)
                .frame(width: 62, height: 28)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.white, lineWidth: 1.8)
                )

            // Crisp rubber sole
            Capsule()
                .fill(accent)
                .frame(width: 64, height: 8)

            // Laces
            HStack(spacing: 4) {
                Capsule().fill(accent).frame(width: 3, height: 7)
                Capsule().fill(accent).frame(width: 3, height: 7)
                Capsule().fill(accent).frame(width: 3, height: 7)
            }
            .offset(x: 4, y: -15)
        }
    }
}

private struct ToteBagArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        ZStack {
            // Handles
            Capsule()
                .stroke(fill, lineWidth: 4.5)
                .frame(width: 24, height: 26)
                .offset(y: -18)

            // Bag body
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(fill)
                .frame(width: 48, height: 42)
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.white, lineWidth: 2)
                )
                .offset(y: 7)

            // Clasp detail
            Circle()
                .fill(accent)
                .frame(width: 6, height: 6)
                .offset(y: -3)
        }
    }
}

private struct SunglassesArtwork: View {
    let fill: Color
    let accent: Color

    var body: some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(fill)
                .frame(width: 24, height: 17)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(Color.white, lineWidth: 1.5)
                )
            Rectangle()
                .fill(accent)
                .frame(width: 6, height: 2.5)
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(fill)
                .frame(width: 24, height: 17)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(Color.white, lineWidth: 1.5)
                )
        }
    }
}
