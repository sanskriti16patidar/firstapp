//
//  CustomizeOptionsSheet.swift
//  StyleSpinner
//
//  Apple Reminders-inspired modal sheet to add, toggle, shuffle, swipe-to-delete,
//  and reset options for the active dial category without cluttering the home screen.
//

import SwiftUI

struct CustomizeOptionsSheet: View {
    @Bindable var store: StyleStore
    @Environment(\.dismiss) private var dismiss

    @State private var newOptionText: String = ""
    @FocusState private var isInputFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                StyleTheme.background
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 12) {
                        categorySegmentedBar
                        addOptionBar

                        if let message = store.guardrailMessage {
                            HStack(spacing: 8) {
                                Image(systemName: "info.circle.fill")
                                    .font(.system(size: 13))
                                Text(message)
                                    .font(.system(size: 13, weight: .medium))
                                    .tracking(-0.1)
                            }
                            .foregroundStyle(StyleTheme.accentTerracotta)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(StyleTheme.accentTerracotta.opacity(0.12))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(StyleTheme.accentTerracotta.opacity(0.28), lineWidth: 0.75)
                            )
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 8)

                    List {
                        Section {
                            ForEach(Array(store.currentOptions.enumerated()), id: \.element.id) { index, option in
                                optionRow(option, index: index)
                                    .listRowBackground(StyleTheme.cardBackground)
                                    .listRowSeparatorTint(StyleTheme.border)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            store.deleteOption(option)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                            .onDelete { offsets in
                                store.deleteOptions(at: offsets)
                            }
                        } header: {
                            HStack {
                                Text("\(store.activeOptions.count) OF \(store.currentOptions.count) ON DIAL")
                                    .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                                    .tracking(1.4)
                                    .foregroundStyle(StyleTheme.secondaryText)

                                Spacer()

                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        store.shuffleActiveMix()
                                    }
                                } label: {
                                    Label("Shuffle Mix", systemImage: "shuffle")
                                        .font(.system(size: 12, weight: .medium))
                                        .tracking(-0.1)
                                        .foregroundStyle(StyleTheme.primaryText)
                                }
                                .buttonStyle(.plain)
                                .disabled(store.isSpinning)
                            }
                            .textCase(nil)
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .scrollDismissesKeyboard(.interactively)
                }
            }
            .navigationTitle("Customize Dial")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        store.resetPresets()
                    } label: {
                        Text("Reset")
                            .font(.system(size: 14.5, weight: .medium))
                            .foregroundStyle(StyleTheme.accentTerracotta)
                    }
                    .disabled(store.isSpinning)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundStyle(StyleTheme.primaryText)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: store.guardrailMessage)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Subviews

    private var categorySegmentedBar: some View {
        HStack(spacing: 4) {
            ForEach(StyleCategory.allCases) { category in
                let isSelected = store.selectedCategory == category
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        store.selectCategory(category)
                    }
                } label: {
                    Text(category.rawValue)
                        .font(.system(size: 12.5, weight: isSelected ? .semibold : .medium))
                        .tracking(-0.15)
                        .foregroundStyle(isSelected ? StyleTheme.specimenInk : StyleTheme.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(isSelected ? StyleTheme.primaryText : Color.clear)
                        )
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
                .stroke(StyleTheme.border, lineWidth: 0.75)
        )
    }

    private var addOptionBar: some View {
        let isInputEmpty = newOptionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        return HStack(spacing: 10) {
            TextField("Add to \(store.selectedCategory.rawValue)...", text: $newOptionText)
                .font(.system(size: 15))
                .tracking(-0.15)
                .foregroundStyle(StyleTheme.primaryText)
                .submitLabel(.done)
                .focused($isInputFocused)
                .onSubmit {
                    submitNewOption()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(StyleTheme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(StyleTheme.border, lineWidth: 0.75)
                )

            Button {
                submitNewOption()
            } label: {
                ZStack {
                    Circle()
                        .fill(StyleTheme.primaryText.opacity(isInputEmpty ? 0.35 : 1.0))
                        .frame(width: 36, height: 36)

                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(StyleTheme.specimenInk)
                }
            }
            .buttonStyle(.plain)
            .disabled(isInputEmpty || store.isSpinning)
            .accessibilityLabel("Add custom option")
        }
    }

    private func optionRow(_ option: StyleOption, index: Int) -> some View {
        HStack(spacing: 12) {
            Button {
                store.toggleOption(option)
            } label: {
                Image(systemName: option.isEnabled ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 21))
                    .foregroundStyle(
                        option.isEnabled ? StyleTheme.primaryText : StyleTheme.secondaryText.opacity(0.45)
                    )
            }
            .buttonStyle(.plain)
            .disabled(store.isSpinning)
            .accessibilityLabel(option.isEnabled ? "Disable \(option.title)" : "Enable \(option.title)")

            Text(option.title)
                .font(.system(size: 15.5, weight: .medium))
                .tracking(-0.2)
                .foregroundStyle(option.isEnabled ? StyleTheme.primaryText : StyleTheme.secondaryText)
                .strikethrough(!option.isEnabled, color: StyleTheme.secondaryText.opacity(0.55))

            Spacer()

            if option.isEnabled {
                let swatches = EditorialLookBoard.board(for: option, category: store.selectedCategory).swatches

                HStack(spacing: -3) {
                    ForEach(swatches, id: \.self) { hex in
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 11, height: 11)
                            .overlay(Circle().stroke(StyleTheme.cardBackground, lineWidth: 1.2))
                    }
                }
            } else {
                Text("HIDDEN")
                    .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                    .tracking(0.9)
                    .foregroundStyle(StyleTheme.secondaryText)
            }
        }
        .padding(.vertical, 3)
    }

    // MARK: - Actions

    private func submitNewOption() {
        if store.addOption(title: newOptionText) {
            newOptionText = ""
            isInputFocused = false
        }
    }
}

#Preview {
    CustomizeOptionsSheet(store: StyleStore())
}
