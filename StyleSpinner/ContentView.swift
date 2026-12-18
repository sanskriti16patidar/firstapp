//
//  ContentView.swift
//  StyleSpinner
//
//  Airy fashion-editorial home screen pairing the watchmaker-inspired Atelier Dial,
//  sleek category underline switcher, and Indyx-style flat-lay spread—keeping
//  option customization and the 7-day Lookbook calendar tucked neatly in modal sheets.
//

import SwiftUI

struct ContentView: View {
    @State private var store = StyleStore()
    @AppStorage("StyleSpinner.lastCategory") private var savedCategoryRawValue: String = StyleCategory.dailyOutfit.rawValue
    @Namespace private var categoryAnimation

    var body: some View {
        ZStack {
            StyleTheme.background
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    headerSection
                    categoryEditorialSwitcher

                    SpinningWheelView(
                        options: store.activeOptions,
                        category: store.selectedCategory,
                        rotation: store.wheelRotation,
                        isSpinning: store.isSpinning,
                        highlightedIndex: store.highlightedSliceIndex,
                        onSpin: {
                            store.spinWheel()
                        },
                        onFlickSpin: { direction, power in
                            store.spinWheel(direction: direction, power: power)
                        },
                        onManualDrag: { newRotation in
                            store.updateManualDragRotation(newRotation)
                        }
                    )
                    .padding(.vertical, 4)

                    TodaysPickCardView(
                        category: store.selectedCategory,
                        pick: store.livePreviewPick,
                        board: store.livePreviewBoard,
                        isSpinning: store.isSpinning,
                        isLockedPick: store.currentPick != nil,
                        isSaved: store.isCurrentPickSaved,
                        isLoggedToday: store.isCurrentPickLoggedToday,
                        skinTone: store.selectedSkinTone,
                        isImportingPhoto: store.isImportingPhoto,
                        customImageProvider: { fileName in
                            store.closetImage(for: fileName)
                        },
                        onTapSkinTone: {
                            store.showSkinToneSheet = true
                        },
                        onRestyle: {
                            store.restyleCurrentBoard()
                        },
                        onImportPhotoData: { data in
                            Task {
                                await store.importClosetPhoto(data: data)
                            }
                        },
                        onRemoveCustomPiece: { uuid in
                            store.removePinnedPieceFromCurrentPick(uuid)
                        },
                        onToggleSave: {
                            store.toggleSaveCurrentBoard()
                        },
                        onWearToday: {
                            store.logCurrentPickForToday()
                        }
                    )
                }
                .padding(.horizontal, 22)
                .padding(.top, 14)
                .padding(.bottom, 36)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .sheet(isPresented: $store.showLookbookSheet) {
            LookbookArchiveSheet(store: store)
        }
        .sheet(isPresented: $store.showCustomizeSheet) {
            CustomizeOptionsSheet(store: store)
        }
        .sheet(isPresented: $store.showSkinToneSheet) {
            SkinToneAdvisorSheet(store: store)
        }
        .onAppear {
            if let restored = StyleCategory(rawValue: savedCategoryRawValue) {
                store.selectedCategory = restored
            }
        }
        .onChange(of: store.selectedCategory) { _, newValue in
            savedCategoryRawValue = newValue.rawValue
        }
        .preferredColorScheme(.light)
    }

    // MARK: - Subviews

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 8) {
                Button {
                    store.showSkinToneSheet = true
                } label: {
                    HStack(spacing: 7) {
                        if let tone = store.selectedSkinTone {
                            Circle()
                                .fill(Color(hex: tone.swatchHex))
                                .frame(width: 22, height: 22)
                                .overlay(
                                    Circle()
                                        .stroke(StyleTheme.specimenInk.opacity(0.25), lineWidth: 1.0)
                                )
                        } else {
                            ZStack {
                                Circle()
                                    .fill(StyleTheme.pastelYellow)
                                    .frame(width: 24, height: 24)

                                Image(systemName: "sparkles")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(StyleTheme.specimenInk)
                            }
                        }

                        Text(store.selectedSkinTone?.shortLabel ?? "Tone Match")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(StyleTheme.primaryText)
                    }
                    .padding(.leading, 6)
                    .padding(.trailing, 11)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(StyleTheme.cardBackground))
                    .overlay(Capsule().stroke(StyleTheme.border, lineWidth: 0.75))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open skin tone outfit advisor")

                Spacer()

                Button {
                    store.showCustomizeSheet = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 11.5, weight: .semibold))
                        Text("\(store.activeOptions.count)")
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                    }
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(StyleTheme.cardBackground))
                    .overlay(Capsule().stroke(StyleTheme.border, lineWidth: 0.75))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Customize dial options")

                Button {
                    store.showLookbookSheet = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "circle.grid.2x2")
                            .font(.system(size: 11.5, weight: .semibold))
                        Text("Clusters")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                        if !store.savedBoards.isEmpty {
                            Text("\(store.savedBoards.count)")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(StyleTheme.specimenInk)
                                .padding(.horizontal, 5.5)
                                .padding(.vertical, 1.5)
                                .background(Capsule().fill(StyleTheme.pastelPink))
                        }
                    }
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(StyleTheme.cardBackground))
                    .overlay(Capsule().stroke(StyleTheme.border, lineWidth: 0.75))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open saved Lookbook and weekly calendar")
            }

            Text("What to Wear Today?")
                .font(.system(size: 29, weight: .bold, design: .rounded))
                .tracking(-0.6)
                .foregroundStyle(StyleTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.82)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var categoryEditorialSwitcher: some View {
        HStack(spacing: 8) {
            ForEach(StyleCategory.allCases) { category in
                let isSelected = store.selectedCategory == category

                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        store.selectCategory(category)
                    }
                } label: {
                    Text(category.rawValue)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .tracking(-0.15)
                        .foregroundStyle(isSelected ? Color.white : StyleTheme.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9.5)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(StyleTheme.specimenInk)
                                    .matchedGeometryEffect(id: "EditorialPill", in: categoryAnimation)
                            } else {
                                Capsule()
                                    .fill(StyleTheme.cardBackground)
                                    .overlay(Capsule().stroke(StyleTheme.border, lineWidth: 0.75))
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview("Editorial Home") {
    ContentView()
}
