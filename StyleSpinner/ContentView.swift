//
//  ContentView.swift
//  StyleSpinner
//
//  Single-screen Daily Fashion & Outfit Spinner combining Tiny Decisions wheel physics,
//  an Indyx-inspired flat-lay lookbook & outfit calendar, and an Apple Reminders option list.
//

import SwiftUI

struct ContentView: View {
    @State private var store = StyleStore()
    @AppStorage("StyleSpinner.lastCategory") private var savedCategoryRawValue: String = StyleCategory.dailyOutfit.rawValue
    @Namespace private var categoryAnimation

    private var formattedTodayDate: String {
        Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    /// Last 7 days ending today for the minimal Indyx-inspired Outfit Calendar strip.
    private var recentWeekDates: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return (-6...0).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: today)
        }
    }

    var body: some View {
        ZStack {
            StyleTheme.background
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    headerSection
                    weeklyCalendarStrip
                    categoryPillSwitcher
                    SpinningWheelView(
                        options: store.activeOptions,
                        rotation: store.wheelRotation,
                        isSpinning: store.isSpinning,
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
                    TodaysPickCardView(
                        category: store.selectedCategory,
                        pick: store.currentPick,
                        isSpinning: store.isSpinning,
                        isSaved: store.isCurrentPickSaved,
                        isLoggedToday: store.isCurrentPickLoggedToday,
                        onToggleSave: {
                            store.toggleSaveCurrentBoard()
                        },
                        onWearToday: {
                            store.logCurrentPickForToday()
                        }
                    )
                    CustomizeOptionsSection(store: store)
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .sheet(isPresented: $store.showLookbookSheet) {
            LookbookArchiveSheet(store: store)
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
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                Text(formattedTodayDate.uppercased())
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .tracking(1.4)
                    .foregroundStyle(StyleTheme.secondaryText)

                Spacer()

                Button {
                    store.showLookbookSheet = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 12, weight: .semibold))
                        Text("Lookbook")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                        if !store.savedBoards.isEmpty {
                            Text("\(store.savedBoards.count)")
                                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                .foregroundStyle(StyleTheme.cardBackground)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(Capsule().fill(StyleTheme.accentTerracotta))
                        }
                    }
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(StyleTheme.cardBackground)
                    )
                    .overlay(
                        Capsule()
                            .stroke(StyleTheme.border, lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open saved Lookbook archive")
            }

            Text("What to Wear Today?")
                .font(.system(size: 29, weight: .semibold, design: .serif))
                .foregroundStyle(StyleTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.82)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var weeklyCalendarStrip: some View {
        HStack(spacing: 6) {
            ForEach(recentWeekDates, id: \.self) { date in
                let isToday = Calendar.current.isDateInToday(date)
                let logged = store.loggedLook(for: date)
                let weekday = date.formatted(.dateTime.weekday(.narrow))
                let dayNumber = date.formatted(.dateTime.day())

                VStack(spacing: 4) {
                    Text(weekday)
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(isToday ? StyleTheme.cardBackground.opacity(0.8) : StyleTheme.secondaryText)

                    Text(dayNumber)
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                        .foregroundStyle(isToday ? StyleTheme.cardBackground : StyleTheme.primaryText)

                    Circle()
                        .fill(logged.map { Color(hex: $0.primaryHex) } ?? Color.clear)
                        .frame(width: 5, height: 5)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isToday ? StyleTheme.primaryText : StyleTheme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(isToday ? Color.clear : StyleTheme.border, lineWidth: 1)
                )
            }
        }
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
