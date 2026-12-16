//
//  ContentView.swift
//  StyleSpinner
//
//  Single-screen Daily Fashion & Outfit Spinner combining Tiny Decisions wheel physics,
//  an Indyx-inspired Today's Pick editorial card, and an Apple Reminders option list.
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
                VStack(spacing: 22) {
                    headerSection
                    categoryPillSwitcher
                    SpinningWheelView(
                        options: store.activeOptions,
                        rotation: store.wheelRotation,
                        isSpinning: store.isSpinning,
                        onSpin: {
                            store.spinWheel()
                        }
                    )
                    TodaysPickCardView(
                        category: store.selectedCategory,
                        pick: store.currentPick,
                        isSpinning: store.isSpinning
                    )
                    CustomizeOptionsSection(store: store)
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.interactively)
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
        VStack(alignment: .leading, spacing: 4) {
            Text(formattedTodayDate.uppercased())
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .tracking(1.4)
                .foregroundStyle(StyleTheme.secondaryText)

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

#Preview {
    ContentView()
}
