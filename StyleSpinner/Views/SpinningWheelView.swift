//
//  SpinningWheelView.swift
//  StyleSpinner
//
//  Interactive segmented spinning wheel with rim pegs, mechanical needle kick,
//  finger-flick drag spin, and press-and-hold turbo charge hub.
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
    let pointerKickAngle: Double
    let isSpinning: Bool
    let onTapSpin: () -> Void
    let onFlickSpin: (_ direction: Double, _ power: Double) -> Void
    let onManualDrag: (_ newRotation: Double, _ delta: Double) -> Void

    @State private var dragStartRotation: Double?
    @State private var previousDragAngle: Double?
    @State private var lastAngularDelta: Double = 0

    @State private var isChargingPower: Bool = false
    @State private var chargeProgress: Double = 0
    @State private var chargeTask: Task<Void, Never>?

    private let wheelSize: CGFloat = 290
    private let centerButtonSize: CGFloat = 86

    var body: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .top) {
                // Rotating segmented wheel with rim pegs & interactive finger-flick gesture
                ZStack {
                    wheelSlicesLayer
                    wheelLabelsLayer
                    wheelPegsLayer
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
                    onTapSpin()
                }
                .padding(.top, 14)

                // Center circular "TAP TO SPIN" / Hold-to-Charge hub button
                centerHubButton
                    .offset(y: 14 + (wheelSize - centerButtonSize) / 2)

                // Fixed 12 o'clock downward pointer needle with mechanical peg kick
                pointerIndicator
                    .rotationEffect(.degrees(pointerKickAngle), anchor: .top)
            }
            .frame(width: wheelSize, height: wheelSize + 14)

            // Subtle interactive hint beneath the wheel
            Text(hintText)
                .font(.system(size: 11.5, weight: .medium, design: .rounded))
                .foregroundStyle(isChargingPower ? StyleTheme.accentTerracotta : StyleTheme.secondaryText)
                .animation(.easeInOut(duration: 0.2), value: isChargingPower)
        }
    }

    private var hintText: String {
        if isChargingPower {
            let percent = Int(chargeProgress * 100)
            return "Charging turbo spin… \(percent)% (release to launch)"
        } else if isSpinning {
            return "Locking in your look…"
        } else {
            return "Tap, flick wheel, or hold center for turbo spin"
        }
    }

    // MARK: - Interactive Gestures

    private var wheelFlickGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard !isSpinning, options.count >= StyleStore.minimumActiveOptions else { return }
                let center = CGPoint(x: wheelSize / 2, y: wheelSize / 2)
                let currentAngle = angleInDegrees(from: center, to: value.location)

                if dragStartRotation == nil {
                    dragStartRotation = rotation
                    previousDragAngle = currentAngle
                    return
                }

                if let prev = previousDragAngle {
                    let delta = shortestAngleDelta(from: prev, to: currentAngle)
                    lastAngularDelta = delta
                    previousDragAngle = currentAngle
                    onManualDrag(rotation + delta, delta)
                }
            }
            .onEnded { value in
                defer {
                    dragStartRotation = nil
                    previousDragAngle = nil
                }
                guard !isSpinning, options.count >= StyleStore.minimumActiveOptions else { return }

                let speed = hypot(value.velocity.width, value.velocity.height)
                let direction: Double = lastAngularDelta >= 0 ? 1.0 : -1.0
                let normalizedPower = min(max((speed - 250) / 1800, 0.25), 1.0)
                onFlickSpin(direction, normalizedPower)
            }
    }

    private var centerHubButton: some View {
        let canSpin = !isSpinning && options.count >= StyleStore.minimumActiveOptions

        return ZStack {
            // Animated Power Charge ring while pressing and holding the hub
            Circle()
                .trim(from: 0, to: isChargingPower ? max(0.05, chargeProgress) : 0)
                .stroke(
                    StyleTheme.accentTerracotta,
                    style: StrokeStyle(lineWidth: 5, lineCap: .round)
                )
                .frame(width: centerButtonSize + 12, height: centerButtonSize + 12)
                .rotationEffect(.degrees(-90))
                .opacity(isChargingPower ? 1 : 0)

            VStack(spacing: 2) {
                Image(systemName: isChargingPower ? "bolt.fill" : (isSpinning ? "sparkles" : "arrow.triangle.2.circlepath"))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(isChargingPower ? StyleTheme.accentTerracotta : StyleTheme.primaryText)

                Text(isChargingPower ? "\(Int(chargeProgress * 100))%" : (isSpinning ? "SPINNING" : "TAP TO\nSPIN"))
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
            .scaleEffect(isChargingPower ? 0.92 : (isSpinning ? 0.95 : 1.0))
            .animation(.easeInOut(duration: 0.16), value: isChargingPower)
            .animation(.easeInOut(duration: 0.2), value: isSpinning)
        }
        .contentShape(Circle())
        .opacity(canSpin || isSpinning ? 1.0 : 0.55)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard canSpin, !isChargingPower else { return }
                    startPowerCharge()
                }
                .onEnded { _ in
                    guard isChargingPower else { return }
                    releasePowerCharge()
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Tap or hold to spin the style wheel")
        .accessibilityAddTraits(.isButton)
    }

    private func startPowerCharge() {
        isChargingPower = true
        chargeProgress = 0
        chargeTask?.cancel()
        chargeTask = Task { @MainActor in
            // Brief 160ms grace threshold so quick taps fire a crisp normal spin immediately.
            try? await Task.sleep(for: .milliseconds(160))
            while !Task.isCancelled && isChargingPower {
                chargeProgress = min(1.0, chargeProgress + 0.06)
                if Int(chargeProgress * 100) % 20 == 0 {
                    let generator = UIImpactFeedbackGenerator(style: .rigid)
                    generator.impactOccurred(intensity: 0.35 + chargeProgress * 0.65)
                }
                if chargeProgress >= 1.0 {
                    break
                }
                try? await Task.sleep(for: .milliseconds(45))
            }
        }
    }

    private func releasePowerCharge() {
        chargeTask?.cancel()
        chargeTask = nil
        let power = chargeProgress
        isChargingPower = false
        chargeProgress = 0

        if power < 0.08 {
            onTapSpin()
        } else {
            onFlickSpin(1.0, max(0.45, power))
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

    /// Tiny perimeter pins at every slice boundary for tactile carnival-wheel realism.
    private var wheelPegsLayer: some View {
        let count = max(options.count, 1)
        let sliceDegrees = 360.0 / Double(count)
        let pegRadius = wheelSize / 2 - 9

        return ZStack {
            ForEach(0..<count, id: \.self) { index in
                let angle = -90.0 + Double(index) * sliceDegrees
                Circle()
                    .fill(StyleTheme.cardBackground)
                    .frame(width: 6, height: 6)
                    .overlay(
                        Circle()
                            .stroke(StyleTheme.primaryText.opacity(0.25), lineWidth: 0.75)
                    )
                    .offset(x: pegRadius)
                    .rotationEffect(.degrees(angle))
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

    // MARK: - Angle Math

    private func angleInDegrees(from center: CGPoint, to point: CGPoint) -> Double {
        atan2(point.y - center.y, point.x - center.x) * 180.0 / .pi
    }

    private func shortestAngleDelta(from oldAngle: Double, to newAngle: Double) -> Double {
        var delta = newAngle - oldAngle
        while delta > 180 { delta -= 360 }
        while delta < -180 { delta += 360 }
        return delta
    }
}

#Preview {
    SpinningWheelView(
        options: StylePresets.defaults(for: .dailyOutfit),
        rotation: 0,
        pointerKickAngle: 0,
        isSpinning: false,
        onTapSpin: {},
        onFlickSpin: { _, _ in },
        onManualDrag: { _, _ in }
    )
    .padding()
    .background(StyleTheme.background)
}
