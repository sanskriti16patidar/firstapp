//
//  CustomizeOptionsSection.swift
//  StyleSpinner
//
//  Apple Reminders-inspired collapsible list to add, toggle, swipe-to-delete,
//  and reset options for the active category.
//

import SwiftUI

struct CustomizeOptionsSection: View {
    @Bindable var store: StyleStore

    @State private var isExpanded: Bool = true
    @State private var newOptionText: String = ""
    @FocusState private var isInputFocused: Bool

    private let rowHeight: CGFloat = 50

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerButton

            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    if let message = store.guardrailMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 13))
                            Text(message)
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                        }
                        .foregroundStyle(StyleTheme.accentTerracotta)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(StyleTheme.accentTerracotta.opacity(0.12))
                        )
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    addOptionBar

                    // Native List enables smooth Apple Reminders-style swipe-to-delete.
                    List {
                        ForEach(Array(store.currentOptions.enumerated()), id: \.element.id) { index, option in
                            optionRow(option, index: index)
                                .listRowInsets(EdgeInsets(top: 0, leading: 6, bottom: 0, trailing: 6))
                                .listRowBackground(Color.clear)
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
                    }
                    .listStyle(.plain)
                    .scrollDisabled(true)
                    .scrollContentBackground(.hidden)
                    .environment(\.defaultMinListRowHeight, rowHeight)
                    .frame(height: CGFloat(store.currentOptions.count) * rowHeight)

                    footerBar
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(StyleTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(StyleTheme.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
        .animation(.easeInOut(duration: 0.25), value: isExpanded)
        .animation(.easeInOut(duration: 0.2), value: store.guardrailMessage)
    }

    // MARK: - Subviews

    private var headerButton: some View {
        Button {
            isExpanded.toggle()
        } label: {
            HStack(spacing: 10) {
                Text("Customize Options")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(StyleTheme.primaryText)

                Text("\(store.activeOptions.count) active")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(StyleTheme.secondaryText)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(StyleTheme.tagBackground)
                    )

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(StyleTheme.secondaryText)
                    .rotationEffect(.degrees(isExpanded ? 0 : -90))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var addOptionBar: some View {
        let isInputEmpty = newOptionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        return HStack(spacing: 10) {
            TextField("Add to \(store.selectedCategory.rawValue)...", text: $newOptionText)
                .font(.system(size: 15, design: .rounded))
                .foregroundStyle(StyleTheme.primaryText)
                .submitLabel(.done)
                .focused($isInputFocused)
                .onSubmit {
                    submitNewOption()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(StyleTheme.subtleSurface)
                )

            Button {
                submitNewOption()
            } label: {
                ZStack {
                    Circle()
                        .fill(StyleTheme.addButtonGreen.opacity(isInputEmpty ? 0.45 : 1.0))
                        .frame(width: 32, height: 32)

                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(StyleTheme.cardBackground)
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
                    .font(.system(size: 22))
                    .foregroundStyle(
                        option.isEnabled ? StyleTheme.primaryText : StyleTheme.secondaryText.opacity(0.5)
                    )
            }
            .buttonStyle(.plain)
            .disabled(store.isSpinning)
            .accessibilityLabel(option.isEnabled ? "Disable \(option.title)" : "Enable \(option.title)")

            Text(option.title)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(option.isEnabled ? StyleTheme.primaryText : StyleTheme.secondaryText)
                .strikethrough(!option.isEnabled, color: StyleTheme.secondaryText.opacity(0.6))

            Spacer()

            if option.isEnabled {
                let activeIndex = store.activeOptions.firstIndex(where: { $0.id == option.id }) ?? index
                let color = StyleTheme.sliceAppearance(
                    at: activeIndex,
                    totalCount: max(store.activeOptions.count, 1)
                ).fill

                Circle()
                    .fill(color)
                    .frame(width: 10, height: 10)
            } else {
                Text("Off")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(StyleTheme.secondaryText)
            }
        }
        .frame(height: rowHeight)
    }

    private var footerBar: some View {
        HStack {
            Text("Swipe left on a row to delete")
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(StyleTheme.secondaryText)

            Spacer()

            Button {
                store.resetPresets()
            } label: {
                Label("Reset Presets", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(StyleTheme.primaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(
                        Capsule()
                            .fill(StyleTheme.tagBackground)
                    )
            }
            .buttonStyle(.plain)
            .disabled(store.isSpinning)
        }
        .padding(.top, 2)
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
    CustomizeOptionsSection(store: StyleStore())
        .padding()
        .background(StyleTheme.background)
}
