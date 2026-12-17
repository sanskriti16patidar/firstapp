//
//  LookbookArchiveSheet.swift
//  StyleSpinner
//
//  Indyx-inspired editorial Lookbook modal featuring the 7-day Outfit Calendar,
//  Vision background-removed Closet Pieces tray, and 2-column Saved Looks grid.
//

import PhotosUI
import SwiftUI

struct LookbookArchiveSheet: View {
    @Bindable var store: StyleStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedDate: Date = Calendar.current.startOfDay(for: .now)
    @State private var selectedClosetPickerItem: PhotosPickerItem?

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    /// Last 7 days ending today for the Indyx-inspired Outfit Calendar strip.
    private var recentWeekDates: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return (-6...0).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: today)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                StyleTheme.background
                    .ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        weeklyCalendarSection
                        closetCutoutsSection
                        savedLookbookSection
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Clusters & Rotation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundStyle(StyleTheme.primaryText)
                }
            }
            .onChange(of: selectedClosetPickerItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self) {
                        await store.importClosetPhoto(data: data)
                    }
                    selectedClosetPickerItem = nil
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - 7-Day Outfit Calendar

    private var weeklyCalendarSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("THIS WEEK'S ROTATION")
                .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                .tracking(1.4)
                .foregroundStyle(StyleTheme.secondaryText)

            HStack(spacing: 6) {
                ForEach(recentWeekDates, id: \.self) { date in
                    let isToday = Calendar.current.isDateInToday(date)
                    let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
                    let logged = store.loggedLook(for: date)
                    let weekday = date.formatted(.dateTime.weekday(.narrow))
                    let dayNumber = date.formatted(.dateTime.day())

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedDate = date
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(weekday)
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(isToday ? StyleTheme.specimenInk.opacity(0.75) : StyleTheme.secondaryText)

                            Text(dayNumber)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(isToday ? StyleTheme.specimenInk : StyleTheme.primaryText)

                            Circle()
                                .fill(logged.map { Color(hex: $0.primaryHex) } ?? Color.clear)
                                .frame(width: 5, height: 5)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(isToday ? StyleTheme.primaryText : StyleTheme.cardBackground)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(
                                    isSelected && !isToday
                                        ? StyleTheme.accentTerracotta
                                        : (isToday ? Color.clear : StyleTheme.border),
                                    lineWidth: isSelected && !isToday ? 1.25 : 0.75
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            if let logged = store.loggedLook(for: selectedDate) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color(hex: logged.primaryHex))
                        .frame(width: 8, height: 8)
                    Text("\(selectedDate.formatted(.dateTime.weekday(.wide))): \(logged.title)")
                        .font(.system(size: 13, weight: .medium))
                        .tracking(-0.2)
                        .foregroundStyle(StyleTheme.primaryText)
                }
                .padding(.top, 2)
            } else {
                Text("Tap Wear Today on any spun look to log \(Calendar.current.isDateInToday(selectedDate) ? "today's outfit" : selectedDate.formatted(.dateTime.weekday(.wide))).")
                    .font(.system(size: 12))
                    .tracking(-0.1)
                    .foregroundStyle(StyleTheme.secondaryText)
            }
        }
    }

    // MARK: - Vision Wardrobe Closet Tray

    private var closetCutoutsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("CLOSET ELEMENTS")
                        .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(StyleTheme.secondaryText)

                    Text("Lifted cleanly from your Photos")
                        .font(.system(size: 12))
                        .tracking(-0.1)
                        .foregroundStyle(StyleTheme.secondaryText.opacity(0.85))
                }

                Spacer()

                PhotosPicker(selection: $selectedClosetPickerItem, matching: .images) {
                    Label(
                        store.isImportingPhoto ? "Cutting..." : "Add Photo",
                        systemImage: "photo.badge.plus"
                    )
                    .font(.system(size: 12, weight: .medium))
                    .tracking(-0.1)
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(StyleTheme.cardBackground))
                    .overlay(Capsule().stroke(StyleTheme.border, lineWidth: 0.75))
                }
                .disabled(store.isImportingPhoto)
            }

            if !store.closetPieces.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(store.closetPieces) { piece in
                            VStack(spacing: 6) {
                                ZStack(alignment: .topTrailing) {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(StyleTheme.specimenMat)
                                        .frame(width: 78, height: 84)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(StyleTheme.border, lineWidth: 0.75)
                                        )

                                    if let image = store.closetImage(for: piece.fileName) {
                                        Image(uiImage: image)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 64, height: 70)
                                            .frame(width: 78, height: 84)
                                            .shadow(color: Color.black.opacity(0.16), radius: 4, x: 0, y: 2)
                                    }

                                    Button {
                                        store.deleteClosetPiece(piece)
                                    } label: {
                                        Image(systemName: "xmark")
                                            .font(.system(size: 8.5, weight: .bold))
                                            .foregroundStyle(StyleTheme.primaryText)
                                            .frame(width: 18, height: 18)
                                            .background(Circle().fill(StyleTheme.specimenInk.opacity(0.84)))
                                    }
                                    .buttonStyle(.plain)
                                    .padding(4)
                                }

                                if store.currentPick != nil {
                                    Button("Pin") {
                                        store.pinClosetPieceToCurrentPick(piece)
                                    }
                                    .font(.system(size: 10.5, weight: .medium))
                                    .foregroundStyle(StyleTheme.primaryText)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 3)
                                    .background(Capsule().fill(StyleTheme.subtleSurface))
                                    .overlay(Capsule().stroke(StyleTheme.border, lineWidth: 0.75))
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    // MARK: - Saved Lookbook Archive

    private var savedLookbookSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("SAVED CLUSTERS")
                    .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                    .tracking(1.4)
                    .foregroundStyle(StyleTheme.secondaryText)

                Text("Your Curated Archive")
                    .font(.system(size: 24, weight: .medium))
                    .tracking(-0.7)
                    .foregroundStyle(StyleTheme.primaryText)
            }

            if store.savedBoards.isEmpty {
                emptyStateCard
            } else {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(store.savedBoards) { board in
                        lookbookGridCard(board)
                    }
                }
            }
        }
    }

    private var emptyStateCard: some View {
        VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "#FAF8F4"), StyleTheme.specimenMat, Color(hex: "#E8E2D7")],
                            center: .center,
                            startRadius: 10,
                            endRadius: 120
                        )
                    )
                    .frame(width: 210, height: 110)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(StyleTheme.border, lineWidth: 0.75)
                    )

                HStack(spacing: -14) {
                    Image(GarmentSilhouette.trenchCoat.assetName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 62, height: 74)
                        .rotationEffect(.degrees(-8))
                        .shadow(color: Color.black.opacity(0.20), radius: 6, x: 1, y: 4)

                    Image(GarmentSilhouette.denim.assetName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 50, height: 74)
                        .rotationEffect(.degrees(5))
                        .shadow(color: Color.black.opacity(0.20), radius: 6, x: 1, y: 4)

                    Image(GarmentSilhouette.crossbodyBag.assetName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 48, height: 56)
                        .rotationEffect(.degrees(-5))
                        .shadow(color: Color.black.opacity(0.20), radius: 6, x: 1, y: 4)
                }
            }

            VStack(spacing: 5) {
                Text("Start your curated archive")
                    .font(.system(size: 17, weight: .medium))
                    .tracking(-0.3)
                    .foregroundStyle(StyleTheme.primaryText)

                Text("Spin the dial and tap Save Look to collect flat-lay boards here.")
                    .font(.system(size: 13))
                    .tracking(-0.1)
                    .foregroundStyle(StyleTheme.secondaryText)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(StyleTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 0.75)
        )
    }

    private func lookbookGridCard(_ saved: SavedLookBoard) -> some View {
        let dummyOption = StyleOption(title: saved.title, tags: saved.tags, symbolName: saved.category.symbolName)
        let editorial = store.boardWithPinnedPieces(for: dummyOption, category: saved.category)

        return VStack(alignment: .leading, spacing: 10) {
            // Mini flat-lay studio cutout thumbnail on softbox-lit specimen mat
            ZStack {
                RadialGradient(
                    colors: [Color(hex: "#FAF8F4"), StyleTheme.specimenMat, Color(hex: "#E8E2D7")],
                    center: .center,
                    startRadius: 10,
                    endRadius: 95
                )

                ForEach(editorial.pieces.prefix(4)) { piece in
                    FlatLayGarmentView(
                        silhouette: piece.silhouette,
                        customImage: piece.customImageFileName.flatMap { store.closetImage(for: $0) },
                        showLabel: false,
                        label: piece.label
                    )
                    .scaleEffect(0.52)
                    .rotationEffect(.degrees(piece.rotationDegrees))
                    .offset(
                        x: (piece.xRatio - 0.5) * 112,
                        y: (piece.yRatio - 0.5) * 104
                    )
                }

                VStack {
                    HStack {
                        Spacer()
                        Button {
                            store.deleteSavedBoard(saved)
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 9.5, weight: .bold))
                                .foregroundStyle(StyleTheme.primaryText)
                                .frame(width: 22, height: 22)
                                .background(Circle().fill(StyleTheme.specimenInk.opacity(0.84)))
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                }
                .padding(7)
            }
            .frame(height: 136)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(StyleTheme.border, lineWidth: 0.75)
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(saved.category.rawValue.uppercased())
                    .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(StyleTheme.secondaryText)

                Text(saved.title)
                    .font(.system(size: 15.5, weight: .medium))
                    .tracking(-0.3)
                    .foregroundStyle(StyleTheme.primaryText)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    ForEach(saved.swatches, id: \.self) { hex in
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 9, height: 9)
                            .overlay(Circle().stroke(StyleTheme.border, lineWidth: 0.75))
                    }
                    Spacer()
                    Text("\(editorial.pieces.count) pcs · \(saved.createdAt.formatted(.dateTime.month(.abbreviated).day()))")
                        .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                        .foregroundStyle(StyleTheme.secondaryText)
                        .lineLimit(1)
                }
                .padding(.top, 2)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(StyleTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 0.75)
        )
    }
}

#Preview {
    LookbookArchiveSheet(store: StyleStore())
}
