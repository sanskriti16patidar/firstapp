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
                        pick: store.currentPick,
                        board: store.currentEditorialBoard,
                        isSpinning: store.isSpinning,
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
    }

    // MARK: - Subviews

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                Text(formattedTodayDate.uppercased())
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .tracking(1.5)
                    .foregroundStyle(StyleTheme.secondaryText)

                Spacer()

                Button {
                    store.showCustomizeSheet = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 11.5, weight: .semibold))
                        Text("\(store.activeOptions.count)")
                            .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 10)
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
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 11.5, weight: .semibold))
                        Text("Lookbook")
                            .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                        if !store.savedBoards.isEmpty {
                            Text("\(store.savedBoards.count)")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundStyle(StyleTheme.cardBackground)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(Capsule().fill(StyleTheme.accentTerracotta))
                        }
                    }
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(StyleTheme.cardBackground))
                    .overlay(Capsule().stroke(StyleTheme.border, lineWidth: 0.75))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open saved Lookbook and weekly calendar")
            }

            Text("What to Wear Today?")
                .font(.system(size: 31, weight: .semibold, design: .serif))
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
                                .font(.system(size: 13.5, weight: isSelected ? .semibold : .medium, design: .rounded))
                                .foregroundStyle(isSelected ? StyleTheme.primaryText : StyleTheme.secondaryText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)

                            ZStack {
                                Rectangle()
                                    .fill(Color.clear)
                                    .frame(height: 1.75)

                                if isSelected {
                                    Rectangle()
                                        .fill(StyleTheme.primaryText)
                                        .frame(height: 1.75)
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
