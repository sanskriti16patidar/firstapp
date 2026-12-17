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
    let rotation: Double
    let isSpinning: Bool
    var highlightedIndex: Int? = nil
    let onSpin: () -> Void
    var onFlickSpin: ((_ direction: Double, _ power: Double) -> Void)?
    var onManualDrag: ((_ newRotation: Double) -> Void)?

    @State private var previousDragAngle: Double?
    @State private var lastAngularDelta: Double = 0

    private let outerBezelSize: CGFloat = 304
    private let dialSize: CGFloat = 274
    private let centerButtonSize: CGFloat = 78

    var body: some View {
        ZStack(alignment: .top) {
            // Stationary watchmaker bezel with architectural degree tick marks
            atelierBezel
                .frame(width: outerBezelSize, height: outerBezelSize)
                .padding(.top, 14)

            // Rotating Atelier Dial segments & typography
            ZStack {
                wheelSlicesLayer
                wheelLabelsLayer
                innerConcentricRing
            }
            .frame(width: dialSize, height: dialSize)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(StyleTheme.primaryText.opacity(0.16), lineWidth: 0.75)
            )
            .rotationEffect(.degrees(rotation))
            .contentShape(Circle())
            .gesture(wheelFlickGesture)
            .onTapGesture {
                onSpin()
            }
            .offset(y: 14 + (outerBezelSize - dialSize) / 2)

            // Stationary center porcelain spin hub
            Button(action: onSpin) {
                ZStack {
                    Circle()
                        .fill(StyleTheme.cardBackground)

                    Circle()
                        .stroke(StyleTheme.primaryText.opacity(0.12), lineWidth: 0.75)
                        .padding(5)

                    VStack(spacing: 3) {
                        Circle()
                            .fill(isSpinning ? StyleTheme.accentTerracotta : StyleTheme.primaryText)
                            .frame(width: 5, height: 5)
                            .scaleEffect(isSpinning ? 1.25 : 1.0)

                        Text(isSpinning ? "SPINNING" : "SPIN")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .tracking(2.0)
                            .foregroundStyle(StyleTheme.primaryText)

                        Text("TAP OR FLICK")
                            .font(.system(size: 7.5, weight: .semibold, design: .rounded))
                            .tracking(0.8)
                            .foregroundStyle(StyleTheme.secondaryText)
                    }
                }
                .frame(width: centerButtonSize, height: centerButtonSize)
                .overlay(
                    Circle()
                        .stroke(StyleTheme.primaryText.opacity(0.14), lineWidth: 0.75)
                )
                .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: 4)
                .scaleEffect(isSpinning ? 0.96 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isSpinning)
            }
            .buttonStyle(.plain)
            .disabled(isSpinning || options.count < StyleStore.minimumActiveOptions)
            .accessibilityLabel("Tap or flick to spin the style dial")
            .offset(y: 14 + (outerBezelSize - centerButtonSize) / 2)

            // Precision 12 o'clock pointer needle
            pointerIndicator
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

    private var atelierBezel: some View {
        ZStack {
            Circle()
                .fill(StyleTheme.cardBackground)
                .shadow(color: Color.black.opacity(0.07), radius: 18, x: 0, y: 10)

            Circle()
                .stroke(StyleTheme.primaryText.opacity(0.14), lineWidth: 0.75)

            // 72 precision bezel degree tick marks
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let outerRadius = min(size.width, size.height) / 2 - 2
                let tickCount = 72

                for idx in 0..<tickCount {
                    let isMajor = idx % 6 == 0
                    let angle = Angle.degrees(Double(idx) * (360.0 / Double(tickCount)) - 90.0).radians
                    let innerRadius = outerRadius - (isMajor ? 7.5 : 4.0)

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
                        with: .color(StyleTheme.primaryText.opacity(isMajor ? 0.38 : 0.16)),
                        lineWidth: isMajor ? 1.0 : 0.65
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
                let appearance = StyleTheme.atelierSliceAppearance(
                    at: index,
                    totalCount: count,
                    isHighlighted: isWinner
                )

                WheelSliceShape(startAngle: start, endAngle: end)
                    .fill(appearance.fill)
                    .overlay(
                        WheelSliceShape(startAngle: start, endAngle: end)
                            .stroke(
                                isWinner
                                    ? StyleTheme.accentTerracotta.opacity(0.45)
                                    : StyleTheme.primaryText.opacity(0.14),
                                lineWidth: isWinner ? 1.2 : 0.75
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
        let labelOffset = radius * (count >= 9 ? 0.65 : 0.63)
        let labelWidth = radius * (count >= 9 ? 0.54 : 0.50)
        let fontSize: CGFloat = count > 9 ? 9.8 : (count > 7 ? 10.6 : 12.0)

        return ZStack {
            ForEach(Array(options.enumerated()), id: \.element.id) { index, option in
                let midAngle = -90.0 + (Double(index) + 0.5) * sliceDegrees
                let normalizedMid = (midAngle.truncatingRemainder(dividingBy: 360) + 360)
                    .truncatingRemainder(dividingBy: 360)
                let shouldFlipForReadability = normalizedMid > 90 && normalizedMid < 270
                let isWinner = highlightedIndex == index
                let appearance = StyleTheme.atelierSliceAppearance(
                    at: index,
                    totalCount: count,
                    isHighlighted: isWinner
                )

                Text(option.title)
                    .font(.system(size: fontSize, weight: isWinner ? .semibold : .medium, design: .serif))
                    .foregroundStyle(appearance.text)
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
            .stroke(StyleTheme.primaryText.opacity(0.09), lineWidth: 0.75)
            .frame(width: centerButtonSize + 14, height: centerButtonSize + 14)
    }

    private var pointerIndicator: some View {
        VStack(spacing: -2) {
            Circle()
                .fill(StyleTheme.accentTerracotta)
                .frame(width: 9, height: 9)
                .overlay(
                    Circle()
                        .stroke(StyleTheme.cardBackground, lineWidth: 1.5)
                )
            WheelPointerShape()
                .fill(StyleTheme.accentTerracotta)
                .frame(width: 14, height: 20)
                .overlay(
                    WheelPointerShape()
                        .stroke(StyleTheme.cardBackground, lineWidth: 1.0)
                )
        }
        .shadow(color: Color.black.opacity(0.16), radius: 4, x: 0, y: 2)
        .accessibilityHidden(true)
    }
}

#Preview {
    SpinningWheelView(
        options: StylePresets.defaults(for: .dailyOutfit).filter(\.isEnabled),
        rotation: 0,
        isSpinning: false,
        highlightedIndex: 0,
        onSpin: {}
    )
    .padding()
    .background(StyleTheme.background)
}
