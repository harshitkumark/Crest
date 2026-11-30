//
//  ManualLogView.swift
//  Crest
//
//  Manual activity quick-log console for Hydration, Workout, and Mindfulness.
//  Preserves AGENTS.md Rules 2 & 3 (server-authoritative scoring, preview estimates).
//

import SwiftUI

public struct ManualLogView: View {
    @StateObject private var viewModel: ManualLogViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(container: AppContainerProtocol = AppContainer.mock) {
        _viewModel = StateObject(wrappedValue: ManualLogViewModel(container: container))
    }

    public var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color.CrestBackground.primary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: CrestSpacing.lg) {
                        // 1. Clean Editorial Header
                        VStack(alignment: .leading, spacing: CrestSpacing.xs) {
                            Text("Quick Log")
                                .font(Font.Crest.titleLarge)
                                .foregroundStyle(Color.CrestText.primary)

                            Text("Manual entries score at 0.5x to protect city leaderboard fairness.")
                                .font(Font.Crest.bodySmall)
                                .foregroundStyle(Color.CrestText.secondary)
                        }
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        .padding(.top, CrestSpacing.sm)

                        // 2. Sliding Discipline Selector
                        CrestSegmentedControl(
                            options: ManualLogType.allCases,
                            selection: Binding(
                                get: { viewModel.selectedType },
                                set: { viewModel.selectType($0) }
                            ),
                            title: { $0.title },
                            accentSelectionText: true,
                            onSelect: { viewModel.selectType($0) }
                        )
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 3. Workout Category Chips
                        if viewModel.selectedType == .workout {
                            VStack(alignment: .leading, spacing: CrestSpacing.sm) {
                                CrestSectionHeader("Workout Type")
                                    .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: CrestSpacing.sm) {
                                        ForEach(WorkoutTypeOption.allOptions) { option in
                                            WorkoutOptionChip(
                                                option: option,
                                                isSelected: viewModel.selectedWorkoutType == option
                                            ) {
                                                HapticManager.shared.selection()
                                                viewModel.selectedWorkoutType = option
                                            }
                                        }
                                    }
                                    .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                                }
                            }
                        }

                        // 4. Consolidated Precision Console + Inline Estimated Preview Footer
                        VStack(spacing: 0) {
                            VStack(spacing: CrestSpacing.lg) {
                                Text("\(viewModel.selectedType.title.uppercased()) AMOUNT")
                                    .font(Font.Crest.telemetry)
                                    .tracking(1.4)
                                    .foregroundStyle(Color.CrestText.secondary)

                                HStack(spacing: CrestSpacing.xl) {
                                    StepperButton(symbol: "minus", accessibilityTitle: "Decrease amount") {
                                        viewModel.decrement()
                                    }

                                    VStack(spacing: 2) {
                                        Text("\(Int(viewModel.quantity))")
                                            .font(.system(size: 52, weight: .heavy).width(.condensed))
                                            .monospacedDigit()
                                            .foregroundStyle(Color.CrestText.primary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                            .contentTransition(reduceMotion ? .identity : .numericText(value: viewModel.quantity))

                                        Text(viewModel.selectedType.unit.uppercased())
                                            .font(Font.Crest.telemetry)
                                            .tracking(1.5)
                                            .foregroundStyle(Color.CrestAccent.soft)
                                    }
                                    .frame(minWidth: 112)
                                    .accessibilityElement(children: .combine)
                                    .accessibilityLabel("Current amount: \(Int(viewModel.quantity)) \(viewModel.selectedType.unit)")
                                    .accessibilityValue("\(Int(viewModel.quantity)) \(viewModel.selectedType.unit)")

                                    StepperButton(symbol: "plus", accessibilityTitle: "Increase amount") {
                                        viewModel.increment()
                                    }
                                }

                                // Quick Presets Row
                                HStack(spacing: CrestSpacing.sm) {
                                    ForEach(viewModel.selectedType.quickPresets, id: \.self) { preset in
                                        let isSelected = viewModel.quantity == preset
                                        Button {
                                            viewModel.selectPreset(preset)
                                        } label: {
                                            Text("\(Int(preset))")
                                                .font(Font.Crest.telemetry)
                                                .monospacedDigit()
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 8)
                                                .background(isSelected ? Color.CrestAccent.primaryMuted : Color.CrestBackground.tertiary)
                                                .foregroundStyle(isSelected ? Color.CrestAccent.soft : Color.CrestText.secondary)
                                                .clipShape(RoundedRectangle(cornerRadius: CrestRadius.sm, style: .continuous))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: CrestRadius.sm, style: .continuous)
                                                        .strokeBorder(
                                                            isSelected ? Color.CrestAccent.primary.opacity(0.6) : Color.CrestBorder.subtle,
                                                            lineWidth: 1
                                                        )
                                                )
                                        }
                                        .buttonStyle(CrestPressableButtonStyle())
                                        .accessibilityLabel("\(Int(preset)) \(viewModel.selectedType.unit)")
                                    }
                                }
                            }
                            .padding(.horizontal, CrestSpacing.lg)
                            .padding(.vertical, CrestSpacing.xl)

                            Divider().background(Color.CrestBorder.subtle)

                            // Integrated Estimate Footer (Rule 2 & 3 Compliance)
                            HStack(alignment: .center) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Estimated Preview")
                                        .font(Font.Crest.caption.weight(.semibold))
                                        .foregroundStyle(Color.CrestText.primary)

                                    Text("Unverified • Daily cap \(viewModel.selectedType.manualDailyCPCap) CP • Server-verified")
                                        .font(Font.Crest.captionSmall)
                                        .foregroundStyle(Color.CrestText.secondary)
                                }

                                Spacer(minLength: CrestSpacing.sm)

                                Text("~\(viewModel.estimatedCP) CP")
                                    .font(Font.Crest.athleticMetric)
                                    .foregroundStyle(Color.CrestAccent.soft)
                            }
                            .padding(.horizontal, CrestSpacing.lg)
                            .padding(.vertical, 14)
                            .background(Color.CrestBackground.primary.opacity(0.35))
                        }
                        .crestCardStyle(cornerRadius: CrestRadius.xl, isElevated: true)
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 5. Submit CTA Button
                        PrimaryButton(
                            "Log \(Int(viewModel.quantity)) \(viewModel.selectedType.unit)",
                            icon: "plus",
                            tone: .bone,
                            isLoading: viewModel.isSubmitting
                        ) {
                            Task {
                                await viewModel.submitActivity()
                            }
                        }
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        if let error = viewModel.errorMessage {
                            Text(error)
                                .font(Font.Crest.caption)
                                .foregroundStyle(Color.CrestSemantic.error)
                                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(.bottom, CrestSpacing.xl)
                }

                // 6. Floating Glass Toast
                if viewModel.showSuccessToast {
                    CrestToastBanner(
                        icon: "checkmark.circle.fill",
                        message: viewModel.successMessage,
                        trailingLabel: "SYNCED",
                        accentColor: Color.CrestSemantic.success
                    )
                    .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                    .padding(.bottom, CrestSpacing.lg)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                            withAnimation(reduceMotion ? nil : MotionTokens.springStandard) {
                                viewModel.showSuccessToast = false
                            }
                        }
                    }
                }
            }
            .animation(reduceMotion ? nil : MotionTokens.springStandard, value: viewModel.showSuccessToast)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct StepperButton: View {
    let symbol: String
    let accessibilityTitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous)
                    .fill(Color.CrestBackground.tertiary)
                    .frame(width: 50, height: 50)
                    .overlay(
                        RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous)
                            .strokeBorder(CrestGradient.specularBorder, lineWidth: 1)
                    )

                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.CrestText.primary)
            }
        }
        .buttonStyle(CrestPressableButtonStyle())
        .accessibilityLabel(accessibilityTitle)
    }
}

private struct WorkoutOptionChip: View {
    let option: WorkoutTypeOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: option.iconName)
                    .font(.system(size: 13, weight: .medium))
                Text(option.name)
                    .font(Font.Crest.caption.weight(.semibold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.CrestAccent.primaryMuted : Color.CrestBackground.secondary)
            .foregroundStyle(isSelected ? Color.CrestAccent.soft : Color.CrestText.secondary)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(
                        isSelected ? Color.CrestAccent.primary.opacity(0.6) : Color.CrestBorder.default,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(CrestPressableButtonStyle())
    }
}

#Preview {
    ManualLogView()
        .preferredColorScheme(.dark)
}
