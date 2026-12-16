//
//  SpinningWheelView.swift
//  StyleSpinner
//
//  Custom SwiftUI segmented spinning wheel with 12 o'clock pointer, center spin button,
//  and responsive finger-flick drag physics.
//

import SwiftUI

/// Draws a single circular sector (pie slice) starting at `startAngle` and ending at `endAngle`.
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

/// Downward-pointing needle indicator fixed at 12 o'clock above the wheel.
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
    let onSpin: () -> Void
    var onFlickSpin: ((_ direction: Double, _ power: Double) -> Void)?
    var onManualDrag: ((_ newRotation: Double) -> Void)?

    @State private var previousDragAngle: Double?
    @State private var lastAngularDelta: Double = 0

    private let wheelSize: CGFloat = 290
    private let centerButtonSize: CGFloat = 86

    var body: some View {
        ZStack(alignment: .top) {
            // Rotating segmented wheel
            ZStack {
                wheelSlicesLayer
                wheelLabelsLayer
            }
            .frame(width: wheelSize, height: wheelSize)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(StyleTheme.background, lineWidth: 5)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 14, x: 0, y: 8)
            .rotationEffect(.degrees(rotation))
            .contentShape(Circle())
            .gesture(wheelFlickGesture)
            .onTapGesture {
                onSpin()
            }
            .padding(.top, 14)

            // Center circular "TAP TO SPIN" hub button (stays stationary while wheel rotates)
            Button(action: onSpin) {
                VStack(spacing: 2) {
                    Image(systemName: isSpinning ? "sparkles" : "arrow.triangle.2.circlepath")
                        .font(.system(size: 14, weight: .bold))
                    Text(isSpinning ? "SPINNING" : "TAP TO\nSPIN")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .tracking(0.8)
                }
                .foregroundStyle(StyleTheme.primaryText)
                .frame(width: centerButtonSize, height: centerButtonSize)
                .background(
                    Circle()
                        .fill(StyleTheme.cardBackground)
                )
                .overlay(
                    Circle()
                        .stroke(StyleTheme.background, lineWidth: 3)
                )
                .shadow(color: Color.black.opacity(0.14), radius: 8, x: 0, y: 4)
                .scaleEffect(isSpinning ? 0.95 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isSpinning)
            }
            .buttonStyle(.plain)
            .disabled(isSpinning || options.count < StyleStore.minimumActiveOptions)
            .accessibilityLabel("Tap to spin the style wheel")
            .offset(y: 14 + (wheelSize - centerButtonSize) / 2)

            // Fixed 12 o'clock downward pointer needle
            pointerIndicator
        }
        .frame(width: wheelSize, height: wheelSize + 14)
    }

    // MARK: - Gestures

    private var wheelFlickGesture: some Gesture {
        DragGesture(minimumDistance: 14)
            .onChanged { value in
                guard !isSpinning, options.count >= StyleStore.minimumActiveOptions else { return }
                let center = CGPoint(x: wheelSize / 2, y: wheelSize / 2)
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

    private var wheelSlicesLayer: some View {
        let count = max(options.count, 1)
        let sliceDegrees = 360.0 / Double(count)

        return ZStack {
            ForEach(Array(options.enumerated()), id: \.element.id) { index, _ in
                let start = Angle.degrees(-90 + Double(index) * sliceDegrees)
                let end = Angle.degrees(-90 + Double(index + 1) * sliceDegrees)
                let appearance = StyleTheme.sliceAppearance(at: index, totalCount: count)

                WheelSliceShape(startAngle: start, endAngle: end)
                    .fill(appearance.fill)
                    .overlay(
                        WheelSliceShape(startAngle: start, endAngle: end)
                            .stroke(StyleTheme.background, lineWidth: 2)
                    )
            }
        }
    }

    private var wheelLabelsLayer: some View {
        let count = max(options.count, 1)
        let sliceDegrees = 360.0 / Double(count)
        let radius = wheelSize / 2
        let labelOffset = radius * 0.62
        let labelWidth = radius * 0.54
        let fontSize: CGFloat = count > 7 ? 11 : 12.5

        return ZStack {
            ForEach(Array(options.enumerated()), id: \.element.id) { index, option in
                let midAngle = -90.0 + (Double(index) + 0.5) * sliceDegrees
                let normalizedMid = (midAngle.truncatingRemainder(dividingBy: 360) + 360)
                    .truncatingRemainder(dividingBy: 360)
                let shouldFlipForReadability = normalizedMid > 90 && normalizedMid < 270
                let appearance = StyleTheme.sliceAppearance(at: index, totalCount: count)

                Text(option.title)
                    .font(.system(size: fontSize, weight: .semibold, design: .rounded))
                    .foregroundStyle(appearance.text)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .frame(width: labelWidth)
                    .rotationEffect(.degrees(shouldFlipForReadability ? 180 : 0))
                    .offset(x: labelOffset)
                    .rotationEffect(.degrees(midAngle))
            }
        }
    }

    private var pointerIndicator: some View {
        VStack(spacing: -3) {
            Circle()
                .fill(StyleTheme.accentTerracotta)
                .frame(width: 10, height: 10)
                .overlay(
                    Circle()
                        .stroke(StyleTheme.cardBackground, lineWidth: 1.5)
                )
            WheelPointerShape()
                .fill(StyleTheme.accentTerracotta)
                .frame(width: 22, height: 22)
                .overlay(
                    WheelPointerShape()
                        .stroke(StyleTheme.cardBackground, lineWidth: 1.5)
                )
        }
        .shadow(color: Color.black.opacity(0.18), radius: 4, x: 0, y: 2)
        .accessibilityHidden(true)
    }
}

#Preview {
    SpinningWheelView(
        options: StylePresets.defaults(for: .dailyOutfit),
        rotation: 0,
        isSpinning: false,
        onSpin: {}
    )
    .padding()
    .background(StyleTheme.background)
}
