//
//  AvatarStepView.swift
//  Crest
//
//  Step 2: Preset Avatar Emblem selection.
//

import SwiftUI

public struct AvatarStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    private let columns = [
        GridItem(.flexible(), spacing: LayoutTokens.spacingM),
        GridItem(.flexible(), spacing: LayoutTokens.spacingM)
    ]

    public init(viewModel: OnboardingViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LayoutTokens.spacingL) {
                VStack(alignment: .leading, spacing: LayoutTokens.spacingS) {
                    Text("Select emblem")
                        .font(Font.Crest.titleLarge)
                        .foregroundStyle(Color.CrestText.primary)

                    Text("Choose the crest that accompanies your rank across your city arena.")
                        .font(Font.Crest.bodySmall)
                        .foregroundStyle(Color.CrestText.secondary)
                }
                .accessibilityElement(children: .combine)

                LazyVGrid(columns: columns, spacing: LayoutTokens.spacingM) {
                    ForEach(viewModel.avatarPresets) { preset in
                        AvatarOptionCard(
                            preset: preset,
                            isSelected: viewModel.selectedAvatar == preset.id
                        ) {
                            HapticManager.shared.selection()
                            viewModel.selectedAvatar = preset.id
                        }
                    }
                }

                Spacer(minLength: 32)

                PrimaryButton(
                    title: "Next: Select Arena",
                    icon: "arrow.right",
                    isEnabled: viewModel.canProceed
                ) {
                    viewModel.nextStep()
                }
            }
            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
            .padding(.top, LayoutTokens.spacingM)
            .padding(.bottom, LayoutTokens.spacingXXL)
        }
    }
}

private struct AvatarOptionCard: View {
    let preset: AvatarPresetOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: CrestSpacing.md) {
                HStack {
                    Spacer()
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(isSelected ? Color.CrestAccent.soft : Color.CrestText.tertiary)
                }

                Image(systemName: preset.iconName)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(isSelected ? Color.CrestAccent.soft : Color.CrestText.primary)
                    .frame(height: 36)

                VStack(spacing: 3) {
                    Text(preset.title)
                        .font(Font.Crest.headline)
                        .foregroundStyle(Color.CrestText.primary)

                    Text(preset.description)
                        .font(Font.Crest.captionSmall)
                        .foregroundStyle(Color.CrestText.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
            .padding(CrestSpacing.md)
            .frame(maxWidth: .infinity, minHeight: 138)
            .crestCardStyle(
                cornerRadius: CrestRadius.lg,
                isHighlighted: isSelected,
                isElevated: isSelected
            )
        }
        .buttonStyle(CrestPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(preset.title) emblem, \(preset.description)")
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : [.isButton])
    }
}
