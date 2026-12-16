//
//  ContentView.swift
//  StyleSpinner
//
//  Single-screen Daily Fashion & Outfit Spinner featuring tactile wheel flick/charge physics,
//  mechanical clicks & needle kick, confetti bursts, 3D-flippable Stylist's Recipe card,
//  Triple-Ring Runway Studio, Closet Vault, Shake-to-Spin, and custom options management.
//

import SwiftUI
import UIKit

struct ContentView: View {
    @State private var store = StyleStore()
    @AppStorage("StyleSpinner.lastCategory") private var savedCategoryRawValue: String = StyleCategory.dailyOutfit.rawValue
    @Namespace private var categoryAnimation

    private var formattedTodayDate: String {
        Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    var body: some View {
        ZStack {
            StyleTheme.background
                .ignoresSafeArea()

            // Invisible shake-motion responder for Shake-to-Spin on physical iPhones.
            ShakeDetectorRepresentable {
                if !store.isSpinning && !store.showTripleSpinStudio {
                    store.spinWheel(direction: Bool.random() ? 1.0 : -1.0, power: 0.75)
                }
            }
            .frame(width: 0, height: 0)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    headerSection
                    categoryPillSwitcher
                    SpinningWheelView(
                        options: store.activeOptions,
                        rotation: store.wheelRotation,
                        pointerKickAngle: store.pointerKickAngle,
                        isSpinning: store.isSpinning,
                        onTapSpin: {
                            store.spinWheel()
                        },
                        onFlickSpin: { direction, power in
                            store.spinWheel(direction: direction, power: power)
                        },
                        onManualDrag: { newRotation, delta in
                            store.updateManualDragRotation(newRotation, delta: delta)
                        }
                    )
                    TodaysPickCardView(
                        category: store.selectedCategory,
                        pick: store.currentPick,
                        isSpinning: store.isSpinning,
                        tripleCombo: store.currentTripleCombo,
                        isComboSaved: store.currentTripleCombo.map { store.isLookSaved($0) } ?? false,
                        onSaveCombo: { combo in
                            store.saveLook(combo)
                        },
                        onOpenTripleSpin: {
                            store.showTripleSpinStudio = true
                        }
                    )
                    CustomizeOptionsSection(store: store)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.interactively)

            ConfettiCannonView(burstID: store.confettiBurstID)
        }
        .sheet(isPresented: $store.showTripleSpinStudio) {
            TripleSpinRunwayView(store: store)
        }
        .sheet(isPresented: $store.showLookbookVault) {
            LookbookVaultSheet(store: store)
        }
        .onAppear {
            if let restored = StyleCategory(rawValue: savedCategoryRawValue) {
                store.selectedCategory = restored
            }
        }
        .onChange(of: store.selectedCategory) { _, newValue in
            savedCategoryRawValue = newValue.rawValue
        }
    }

    // MARK: - Subviews

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 8) {
                Text(formattedTodayDate.uppercased())
                    .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                    .tracking(1.4)
                    .foregroundStyle(StyleTheme.secondaryText)

                Spacer()

                Button {
                    store.isSoundEnabled.toggle()
                    store.triggerImpact(style: .light)
                } label: {
                    Image(systemName: store.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(StyleTheme.primaryText)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(StyleTheme.subtleSurface))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(store.isSoundEnabled ? "Mute wheel clicks" : "Enable wheel clicks")

                Button {
                    store.showLookbookVault = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "hanger")
                            .font(.system(size: 13, weight: .semibold))
                        if !store.savedLooks.isEmpty {
                            Text("\(store.savedLooks.count)")
                                .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        }
                    }
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .background(Capsule().fill(StyleTheme.subtleSurface))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open Lookbook Vault")

                Button {
                    store.showTripleSpinStudio = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 12, weight: .bold))
                        Text("Triple Spin")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(StyleTheme.cardBackground)
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(Capsule().fill(StyleTheme.accentTerracotta))
                    .shadow(color: StyleTheme.accentTerracotta.opacity(0.28), radius: 6, x: 0, y: 3)
                }
                .buttonStyle(.plain)
                .disabled(store.isSpinning)
            }

            Text("What to Wear Today?")
                .font(.system(size: 30, weight: .semibold, design: .serif))
                .foregroundStyle(StyleTheme.primaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var categoryPillSwitcher: some View {
        HStack(spacing: 4) {
            ForEach(StyleCategory.allCases) { category in
                let isSelected = store.selectedCategory == category

                Button {
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                        store.selectCategory(category)
                    }
                } label: {
                    Text(category.rawValue)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(isSelected ? StyleTheme.cardBackground : StyleTheme.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(StyleTheme.primaryText)
                                    .matchedGeometryEffect(id: "ActiveCategoryPill", in: categoryAnimation)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(StyleTheme.subtleSurface)
        )
        .overlay(
            Capsule()
                .stroke(StyleTheme.border, lineWidth: 1)
        )
    }
}

// MARK: - Shake-to-Spin Detector

private struct ShakeDetectorRepresentable: UIViewControllerRepresentable {
    let onShake: () -> Void

    func makeUIViewController(context: Context) -> ShakeResponderViewController {
        let controller = ShakeResponderViewController()
        controller.onShake = onShake
        return controller
    }

    func updateUIViewController(_ uiViewController: ShakeResponderViewController, context: Context) {
        uiViewController.onShake = onShake
    }
}

private final class ShakeResponderViewController: UIViewController {
    var onShake: (() -> Void)?

    override var canBecomeFirstResponder: Bool { true }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        becomeFirstResponder()
    }

    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        super.motionEnded(motion, with: event)
        if motion == .motionShake {
            onShake?()
        }
    }
}

#Preview {
    ContentView()
}
