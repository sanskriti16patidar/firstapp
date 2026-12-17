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

    private var formattedTodayDate: String {
        Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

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
                        isImportingPhoto: store.isImportingPhoto,
                        customImageProvider: { fileName in
                            store.closetImage(for: fileName)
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
        .onAppear {
            if let restored = StyleCategory(rawValue: savedCategoryRawValue) {
                store.selectedCategory = restored
            }
        }
        .onChange(of: store.selectedCategory) { _, newValue in
            savedCategoryRawValue = newValue.rawValue
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Subviews

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkle")
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(StyleTheme.primaryText)

                    Text(formattedTodayDate.uppercased())
                        .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(StyleTheme.secondaryText)
                }

                Spacer()

                Button {
                    store.showCustomizeSheet = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 11, weight: .medium))
                        Text("\(store.activeOptions.count)")
                            .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                    }
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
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
                            .font(.system(size: 11, weight: .medium))
                        Text("Clusters")
                            .font(.system(size: 11.5, weight: .medium))
                        if !store.savedBoards.isEmpty {
                            Text("\(store.savedBoards.count)")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundStyle(StyleTheme.specimenInk)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(Capsule().fill(StyleTheme.primaryText))
                        }
                    }
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(StyleTheme.cardBackground))
                    .overlay(Capsule().stroke(StyleTheme.border, lineWidth: 0.75))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open saved Lookbook and weekly calendar")
            }

            Text("What to Wear Today?")
                .font(.system(size: 30, weight: .medium))
                .tracking(-0.9)
                .foregroundStyle(StyleTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.82)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var categoryEditorialSwitcher: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(StyleCategory.allCases) { category in
                    let isSelected = store.selectedCategory == category

                    Button {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                            store.selectCategory(category)
                        }
                    } label: {
                        VStack(spacing: 9) {
                            Text(category.rawValue)
                                .font(.system(size: 13.5, weight: isSelected ? .medium : .regular))
                                .tracking(-0.2)
                                .foregroundStyle(isSelected ? StyleTheme.primaryText : StyleTheme.secondaryText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)

                            ZStack {
                                Rectangle()
                                    .fill(Color.clear)
                                    .frame(height: 1.5)

                                if isSelected {
                                    Rectangle()
                                        .fill(StyleTheme.primaryText)
                                        .frame(height: 1.5)
                                        .matchedGeometryEffect(id: "EditorialTabRule", in: categoryAnimation)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }

            Rectangle()
                .fill(StyleTheme.border)
                .frame(height: 0.75)
        }
    }
}

#Preview("Editorial Home") {
    ContentView()
}
