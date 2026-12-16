//
//  ConfettiCannonView.swift
//  StyleSpinner
//
//  Physics-driven editorial confetti celebration burst using Canvas and TimelineView.
//

import SwiftUI

private struct ConfettiParticle: Identifiable {
    let id = UUID()
    let startXRatio: Double
    let startYRatio: Double
    let vx: Double
    let vy: Double
    let spinRate: Double
    let initialAngle: Double
    let width: Double
    let height: Double
    let color: Color
    let isCircle: Bool
}

struct ConfettiCannonView: View {
    let burstID: UUID?

    @State private var particles: [ConfettiParticle] = []
    @State private var burstStartDate: Date?

    private let palette: [Color] = [
        Color(hex: "#E0533C"),
        Color(hex: "#3E6FE3"),
        Color(hex: "#F3A832"),
        Color(hex: "#4EA374"),
        Color(hex: "#F293A2"),
        Color(hex: "#1F2436")
    ]

    var body: some View {
        TimelineView(.animation(paused: burstStartDate == nil)) { timeline in
            Canvas { context, size in
                guard let start = burstStartDate else { return }
                let elapsed = timeline.date.timeIntervalSince(start)
                guard elapsed >= 0, elapsed < 2.6 else { return }

                let gravity = 760.0
                let fade = max(0.0, 1.0 - max(0.0, elapsed - 1.5) / 1.1)

                for p in particles {
                    // Air drag slows horizontal motion smoothly.
                    let drag = 1.0 - exp(-2.2 * elapsed)
                    let x = size.width * p.startXRatio + (p.vx / 2.2) * drag
                    let y = size.height * p.startYRatio + p.vy * elapsed + 0.5 * gravity * elapsed * elapsed

                    guard y < size.height + 40 else { continue }

                    let angle = Angle.radians(p.initialAngle + p.spinRate * elapsed)
                    let wobbleScale = max(0.25, abs(cos(elapsed * p.spinRate * 1.3)))

                    context.drawLayer { layerContext in
                        layerContext.opacity = fade
                        layerContext.translateBy(x: x, y: y)
                        layerContext.rotate(by: angle)
                        layerContext.scaleBy(x: 1.0, y: wobbleScale)

                        let rect = CGRect(
                            x: -p.width / 2,
                            y: -p.height / 2,
                            width: p.width,
                            height: p.height
                        )
                        if p.isCircle {
                            layerContext.fill(Path(ellipseIn: rect), with: .color(p.color))
                        } else {
                            layerContext.fill(
                                Path(roundedRect: rect, cornerRadius: 2),
                                with: .color(p.color)
                            )
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
        .onChange(of: burstID) { _, newValue in
            guard newValue != nil else { return }
            launchBurst()
        }
    }

    private func launchBurst() {
        var newParticles: [ConfettiParticle] = []
        for index in 0..<72 {
            let spreadAngle = Double.random(in: -Double.pi * 0.92 ... -Double.pi * 0.08)
            let speed = Double.random(in: 260...680)
            newParticles.append(
                ConfettiParticle(
                    startXRatio: Double.random(in: 0.35...0.65),
                    startYRatio: 0.33,
                    vx: cos(spreadAngle) * speed,
                    vy: sin(spreadAngle) * speed,
                    spinRate: Double.random(in: -9...9),
                    initialAngle: Double.random(in: 0...(2 * .pi)),
                    width: Double.random(in: 7...13),
                    height: Double.random(in: 5...9),
                    color: palette[index % palette.count],
                    isCircle: index % 4 == 0
                )
            )
        }

        particles = newParticles
        burstStartDate = .now

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.7))
            if let start = burstStartDate, Date().timeIntervalSince(start) >= 2.6 {
                burstStartDate = nil
                particles = []
            }
        }
    }
}
