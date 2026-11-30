//
//  HabitStepView.swift
//  Crest
//
//  Step 4: Habit Selection inside a unified grouped container with Daily CP Caps.
//

import SwiftUI

public struct HabitStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    public init(viewModel: OnboardingViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: LayoutTokens.spacingL) {
                    VStack(alignment: .leading, spacing: LayoutTokens.spacingS) {
                        Text("Pick your habits")
                            .font(Font.Crest.titleLarge)
                            .foregroundStyle(Color.CrestText.primary)

                        Text("Select which disciplines earn CP each day. You can change these anytime in Settings.")
                            .font(Font.Crest.bodySmall)
                            .foregroundStyle(Color.CrestText.secondary)
                    }
                    .accessibilityElement(children: .combine)

                    CrestSectionHeader(
                        "Disciplines",
                        trailingText: "\(viewModel.selectedHabitIds.count)/\(viewModel.habits.count) SELECTED (REC: 3+)",
                        trailingColor: viewModel.selectedHabitIds.count >= 3 ? Color.CrestSemantic.success : Color.CrestAccent.soft
                    )

                    CrestGroupedSurface {
                        ForEach(Array(viewModel.habits.enumerated()), id: \.element.id) { index, habit in
                            if index > 0 {
                                Divider()
                                    .background(Color.CrestBorder.subtle)
                                    .padding(.leading, 52)
                            }
                            HabitSelectionRow(
                                habit: habit,
                                isSelected: viewModel.selectedHabitIds.contains(habit.id)
                            ) {
                                viewModel.toggleHabit(id: habit.id)
                            }
                        }
                    }

                    Spacer(minLength: 32)
                }
                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                .padding(.top, LayoutTokens.spacingM)
                .padding(.bottom, LayoutTokens.spacingXXL)
            }

            VStack(spacing: 0) {
                Divider().background(Color.CrestBorder.subtle)

                PrimaryButton(
                    title: "Next: Permissions",
                    icon: "arrow.right",
                    isEnabled: viewModel.canProceed
                ) {
                    viewModel.nextStep()
                }
                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                .padding(.vertical, LayoutTokens.spacingM)
            }
            .background(Color.CrestBackground.primary)
        }
    }
}

private struct HabitSelectionRow: View {
    let habit: Habit
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: CrestSpacing.md) {
                Image(systemName: CrestIconCatalog.habitIcon(for: habit.key))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(isSelected ? Color.CrestAccent.soft : Color.CrestText.secondary)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: CrestSpacing.sm) {
                        Text(habit.displayName)
                            .font(Font.Crest.headline)
                            .foregroundStyle(Color.CrestText.primary)

                        if habit.manualAllowed {
                            Text("Manual")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(Color.CrestText.secondary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.CrestBackground.tertiary)
                                .clipShape(Capsule())
                        }
                    }

                    Text("Unit: \(habit.unit)  •  Cap \(habit.dailyCPCap) CP/day")
                        .font(Font.Crest.captionSmall)
                        .foregroundStyle(Color.CrestText.secondary)
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(isSelected ? Color.CrestSemantic.success : Color.CrestText.tertiary)
            }
            .padding(.horizontal, CrestSpacing.lg)
            .padding(.vertical, 14)
            .background(isSelected ? Color.CrestSemantic.success.opacity(0.06) : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(habit.displayName), max \(habit.dailyCPCap) CP per day")
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : [.isButton])
    }
}
