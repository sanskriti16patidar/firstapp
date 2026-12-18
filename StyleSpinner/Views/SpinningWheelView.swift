//
//  SpinningWheelView.swift
//  StyleSpinner
//
//  Luxury "Atelier Dial" fashion spinner featuring a watchmaker-inspired degree bezel,
//  warm parchment & linen tonal segments, hairline dividers, active slice highlight,
//  and responsive finger-flick drag physics.
//

import SwiftUI

/// Draws a single circular sector (slice) starting at `startAngle` and ending at `endAngle`.
struct WheelSliceShape: Shape {
    let startAngle: Angle
    let endAngle: Angle

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        path.move(to: center)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

/// Precision downward-pointing needle indicator fixed at 12 o'clock above the dial.
struct WheelPointerShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let topLeft = CGPoint(x: rect.minX, y: rect.minY)
        let topRight = CGPoint(x: rect.maxX, y: rect.minY)
        let tip = CGPoint(x: rect.midX, y: rect.maxY)

        path.move(to: topLeft)
        path.addLine(to: topRight)
        path.addLine(to: tip)
        path.closeSubpath()
        return path
    }
}

struct SpinningWheelView: View {
    let options: [StyleOption]
    var category: StyleCategory = .dailyOutfit
    let rotation: Double
    let isSpinning: Bool
    var highlightedIndex: Int? = nil
    let onSpin: () -> Void
    var onFlickSpin: ((_ direction: Double, _ power: Double) -> Void)?
    var onManualDrag: ((_ newRotation: Double) -> Void)?

    @State private var previousDragAngle: Double?
    @State private var lastAngularDelta: Double = 0

    private let outerBezelSize: CGFloat = 312
    private let dialSize: CGFloat = 282
    private let centerButtonSize: CGFloat = 76

    /// Joyful 10-tone pastel spectrum inspired by the moodboard's color-blocked ring.
    private static let pastelSlicePalette: [String] = [
        "#F6DB6F", // Butter Yellow
        "#F3BCE0", // Blossom Pink
        "#A9C8F5", // Sky Periwinkle
        "#BBE093", // Fresh Mint
        "#C9BDF4", // Soft Lavender
        "#F6BC8E", // Warm Peach
        "#F5B7C8", // Blush Rose
        "#A3DCD4", // Seafoam Aqua
        "#F7D08A", // Honey Apricot
        "#D3C4F5"  // Lilac Mist
    ]

    private func sliceColor(at index: Int, totalCount: Int) -> Color {
        let palette = Self.pastelSlicePalette
        var colorIndex = index % palette.count
        if totalCount > 1 && index == totalCount - 1 && colorIndex == 0 {
            colorIndex = 1
        }
        return Color(hex: palette[colorIndex])
    }

    private var currentAlignedIndex: Int {
        if let highlightedIndex, options.indices.contains(highlightedIndex) {
            return highlightedIndex
        }
        return StyleStore.winningSliceIndex(forRotation: rotation, sliceCount: max(options.count, 1))
    }

    var body: some View {
        let count = max(options.count, 1)
        let alignedColor = sliceColor(at: currentAlignedIndex, totalCount: count)

        ZStack(alignment: .top) {
            // Soft diffused pastel aura behind the dial reflecting the aligned slice
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            alignedColor.opacity(isSpinning ? 0.55 : 0.34),
                            alignedColor.opacity(0.10),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 32,
                        endRadius: outerBezelSize * 0.62
                    )
                )
                .frame(width: outerBezelSize * 1.22, height: outerBezelSize * 1.22)
                .offset(y: 14 - outerBezelSize * 0.11)
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: 0.3), value: currentAlignedIndex)

            // Stationary crisp white watchmaker bezel with charcoal degree ticks
            atelierBezel(accentColor: alignedColor)
                .frame(width: outerBezelSize, height: outerBezelSize)
                .padding(.top, 14)

            // Rotating pastel dial segments & dark charcoal typography
            ZStack {
                wheelSlicesLayer
                wheelLabelsLayer
                innerConcentricRing
            }
            .frame(width: dialSize, height: dialSize)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(StyleTheme.border, lineWidth: 1.0)
            )
            .rotationEffect(.degrees(rotation))
            .contentShape(Circle())
            .gesture(wheelFlickGesture)
            .onTapGesture {
                onSpin()
            }
            .offset(y: 14 + (outerBezelSize - dialSize) / 2)

            // Stationary Blossom Pink center spin hub
            Button(action: onSpin) {
                ZStack {
                    Circle()
                        .fill(StyleTheme.pastelPink)

                    Circle()
                        .stroke(Color.white.opacity(0.85), lineWidth: 2.5)
                        .padding(3)

                    VStack(spacing: 2.5) {
                        Circle()
                            .fill(isSpinning ? StyleTheme.accentTerracotta : StyleTheme.specimenInk)
                            .frame(width: 6.5, height: 6.5)
                            .scaleEffect(isSpinning ? 1.25 : 1.0)

                        Text(isSpinning ? "ORBITING" : "SPIN")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .tracking(1.5)
                            .foregroundStyle(StyleTheme.specimenInk)

                        Text("TAP OR FLICK")
                            .font(.system(size: 6.5, weight: .semibold, design: .monospaced))
                            .tracking(0.4)
                            .foregroundStyle(StyleTheme.specimenInk.opacity(0.72))
                    }
                }
                .frame(width: centerButtonSize, height: centerButtonSize)
                .overlay(
                    Circle()
                        .stroke(StyleTheme.specimenInk, lineWidth: 1.75)
                )
                .shadow(color: Color.black.opacity(0.14), radius: 10, x: 0, y: 4)
                .scaleEffect(isSpinning ? 0.95 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isSpinning)
            }
            .buttonStyle(.plain)
            .disabled(isSpinning || options.count < StyleStore.minimumActiveOptions)
            .accessibilityLabel("Tap or flick to spin the style dial")
            .offset(y: 14 + (outerBezelSize - centerButtonSize) / 2)

            // Precision 12 o'clock pointer needle
            pointerIndicator(accentColor: alignedColor)
        }
        .frame(width: outerBezelSize, height: outerBezelSize + 14)
    }

    // MARK: - Gestures

    private var wheelFlickGesture: some Gesture {
        DragGesture(minimumDistance: 14)
            .onChanged { value in
                guard !isSpinning, options.count >= StyleStore.minimumActiveOptions else { return }
                let center = CGPoint(x: dialSize / 2, y: dialSize / 2)
                let currentAngle = atan2(value.location.y - center.y, value.location.x - center.x) * 180.0 / .pi

                guard let prev = previousDragAngle else {
                    previousDragAngle = currentAngle
                    return
                }

                var delta = currentAngle - prev
                while delta > 180 { delta -= 360 }
                while delta < -180 { delta += 360 }

                lastAngularDelta = delta
                previousDragAngle = currentAngle
                onManualDrag?(rotation + delta)
            }
            .onEnded { value in
                previousDragAngle = nil
                guard !isSpinning, options.count >= StyleStore.minimumActiveOptions else { return }
                let speed = hypot(value.velocity.width, value.velocity.height)
                let direction: Double = lastAngularDelta >= 0 ? 1.0 : -1.0
                let power = min(max((speed - 250) / 1600, 0.2), 1.0)
                if let onFlickSpin {
                    onFlickSpin(direction, power)
                } else {
                    onSpin()
                }
            }
    }

    // MARK: - Subviews

    private func atelierBezel(accentColor: Color) -> some View {
        ZStack {
            Circle()
                .fill(StyleTheme.cardBackground)
                .shadow(color: Color.black.opacity(0.08), radius: 18, x: 0, y: 8)

            Circle()
                .stroke(
                    LinearGradient(
                        colors: [accentColor.opacity(0.65), StyleTheme.border, accentColor.opacity(0.35)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1.25
                )

            // 72 precision bezel degree tick marks
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let outerRadius = min(size.width, size.height) / 2 - 2
                let tickCount = 72

                for idx in 0..<tickCount {
                    let isMajor = idx % 6 == 0
                    let angle = Angle.degrees(Double(idx) * (360.0 / Double(tickCount)) - 90.0).radians
                    let innerRadius = outerRadius - (isMajor ? 8.0 : 4.0)

                    let p1 = CGPoint(
                        x: center.x + cos(angle) * innerRadius,
                        y: center.y + sin(angle) * innerRadius
                    )
                    let p2 = CGPoint(
                        x: center.x + cos(angle) * outerRadius,
                        y: center.y + sin(angle) * outerRadius
                    )

                    var path = Path()
                    path.move(to: p1)
                    path.addLine(to: p2)

                    context.stroke(
                        path,
                        with: .color(StyleTheme.specimenInk.opacity(isMajor ? 0.36 : 0.14)),
                        lineWidth: isMajor ? 1.1 : 0.65
                    )
                }
            }
        }
    }

    private var wheelSlicesLayer: some View {
        let count = max(options.count, 1)
        let sliceDegrees = 360.0 / Double(count)

        return ZStack {
            ForEach(Array(options.enumerated()), id: \.element.id) { index, _ in
                let start = Angle.degrees(-90 + Double(index) * sliceDegrees)
                let end = Angle.degrees(-90 + Double(index + 1) * sliceDegrees)
                let isWinner = highlightedIndex == index
                let baseColor = sliceColor(at: index, totalCount: count)

                Group {
                    if isWinner {
                        WheelSliceShape(startAngle: start, endAngle: end)
                            .fill(StyleTheme.specimenInk)
                    } else {
                        WheelSliceShape(startAngle: start, endAngle: end)
                            .fill(
                                RadialGradient(
                                    colors: [
                                        baseColor.opacity(0.84),
                                        baseColor
                                    ],
                                    center: .center,
                                    startRadius: centerButtonSize * 0.4,
                                    endRadius: dialSize * 0.54
                                )
                            )
                    }
                }
                .overlay(
                    WheelSliceShape(startAngle: start, endAngle: end)
                        .stroke(
                            isWinner
                                ? StyleTheme.specimenInk
                                : Color.white,
                            lineWidth: isWinner ? 1.5 : 1.5
                        )
                )
            }
        }
        .animation(.easeInOut(duration: 0.25), value: highlightedIndex)
    }

    private var wheelLabelsLayer: some View {
        let count = max(options.count, 1)
        let sliceDegrees = 360.0 / Double(count)
        let radius = dialSize / 2
        let labelOffset = radius * (count >= 9 ? 0.64 : 0.62)
        let labelWidth = radius * (count >= 9 ? 0.54 : 0.50)
        let fontSize: CGFloat = count > 9 ? 9.8 : (count > 7 ? 10.6 : 11.8)

        return ZStack {
            ForEach(Array(options.enumerated()), id: \.element.id) { index, option in
                let midAngle = -90.0 + (Double(index) + 0.5) * sliceDegrees
                let normalizedMid = (midAngle.truncatingRemainder(dividingBy: 360) + 360)
                    .truncatingRemainder(dividingBy: 360)
                let shouldFlipForReadability = normalizedMid > 90 && normalizedMid < 270
                let isWinner = highlightedIndex == index

                Text(option.title)
                    .font(.system(size: fontSize, weight: isWinner ? .bold : .semibold, design: .rounded))
                    .tracking(-0.2)
                    .foregroundStyle(isWinner ? Color.white : StyleTheme.specimenInk)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.68)
                    .frame(width: labelWidth)
                    .rotationEffect(.degrees(shouldFlipForReadability ? 180 : 0))
                    .offset(x: labelOffset)
                    .rotationEffect(.degrees(midAngle))
            }
        }
    }

    private var innerConcentricRing: some View {
        Circle()
            .stroke(Color.white.opacity(0.65), lineWidth: 1.0)
            .frame(width: centerButtonSize + 14, height: centerButtonSize + 14)
    }

    private func pointerIndicator(accentColor: Color) -> some View {
        VStack(spacing: -2) {
            Circle()
                .fill(isSpinning ? StyleTheme.accentTerracotta : StyleTheme.pastelPink)
                .frame(width: 10.5, height: 10.5)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: 1.75)
                )
            WheelPointerShape()
                .fill(StyleTheme.specimenInk)
                .frame(width: 13, height: 19)
                .overlay(
                    WheelPointerShape()
                        .stroke(Color.white, lineWidth: 1.25)
                )
        }
        .shadow(color: Color.black.opacity(0.18), radius: 5, x: 0, y: 2)
        .accessibilityHidden(true)
    }
}

#Preview {
    SpinningWheelView(
        options: StylePresets.defaults(for: .dailyOutfit).filter(\.isEnabled),
        category: .dailyOutfit,
        rotation: 0,
        isSpinning: false,
        highlightedIndex: 0,
        onSpin: {}
    )
    .padding()
    .background(StyleTheme.background)
    .preferredColorScheme(.light)
}
