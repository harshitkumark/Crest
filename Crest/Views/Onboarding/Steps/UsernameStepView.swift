//
//  UsernameStepView.swift
//  Crest
//
//  Step 1: Minimalist Username & Display Name selection.
//

import SwiftUI

public struct UsernameStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @FocusState private var isUsernameFocused: Bool
    @FocusState private var isDisplayNameFocused: Bool

    public init(viewModel: OnboardingViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LayoutTokens.spacingXL) {
                VStack(alignment: .leading, spacing: LayoutTokens.spacingS) {
                    Text("Claim your tag")
                        .font(Font.Crest.titleLarge)
                        .foregroundStyle(Color.CrestText.primary)

                    Text("Your unique handle on city and global leaderboards. Athletes see this when you climb past them.")
                        .font(Font.Crest.bodySmall)
                        .foregroundStyle(Color.CrestText.secondary)
                }
                .accessibilityElement(children: .combine)

                VStack(alignment: .leading, spacing: CrestSpacing.lg) {
                    // Username Input
                    VStack(alignment: .leading, spacing: CrestSpacing.sm) {
                        CrestSectionHeader("Username")

                        HStack(spacing: LayoutTokens.spacingS) {
                            Text("@")
                                .font(Font.Crest.headline)
                                .foregroundStyle(Color.CrestAccent.soft)

                            TextField("username", text: $viewModel.username)
                                .font(Font.Crest.headline)
                                .foregroundStyle(Color.CrestText.primary)
                                .autocorrectionDisabled(true)
                                .textInputAutocapitalization(.never)
                                .focused($isUsernameFocused)
                                .accessibilityLabel("Username handle")
                                .accessibilityHint("Enter 3 to 20 lowercase letters, numbers, and underscores")

                            if !viewModel.username.isEmpty {
                                Image(systemName: viewModel.isUsernameValid ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                                    .foregroundStyle(viewModel.isUsernameValid ? Color.CrestSemantic.success : Color.CrestSemantic.warning)
                                    .accessibilityHidden(true)
                            }
                        }
                        .padding(.horizontal, CrestSpacing.md)
                        .frame(minHeight: 50)
                        .background(Color.CrestBackground.secondary)
                        .clipShape(RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous)
                                .strokeBorder(strokeColor, lineWidth: 1)
                        )

                        if let msg = viewModel.usernameValidationMessage {
                            Text(msg)
                                .font(Font.Crest.caption)
                                .foregroundStyle(viewModel.isUsernameValid ? Color.CrestSemantic.success : Color.CrestSemantic.warning)
                                .accessibilityLabel("Validation status: \(msg)")
                        } else {
                            Text("3–20 characters: lowercase letters, numbers, underscores")
                                .font(Font.Crest.captionSmall)
                                .foregroundStyle(Color.CrestText.tertiary)
                        }
                    }

                    // Display Name Input
                    VStack(alignment: .leading, spacing: CrestSpacing.sm) {
                        CrestSectionHeader("Display Name", trailingText: "OPTIONAL", trailingColor: Color.CrestText.tertiary)

                        TextField("e.g. Alex Mercer", text: $viewModel.displayName)
                            .font(Font.Crest.body)
                            .foregroundStyle(Color.CrestText.primary)
                            .focused($isDisplayNameFocused)
                            .padding(.horizontal, CrestSpacing.md)
                            .frame(minHeight: 50)
                            .background(Color.CrestBackground.secondary)
                            .clipShape(RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous)
                                    .strokeBorder(
                                        isDisplayNameFocused ? Color.CrestAccent.primary.opacity(0.65) : Color.CrestBorder.default,
                                        lineWidth: 1
                                    )
                            )
                            .accessibilityLabel("Display name")
                    }
                }

                Spacer(minLength: 32)

                PrimaryButton(
                    title: "Next: Choose Emblem",
                    icon: "arrow.right",
                    isEnabled: viewModel.canProceed
                ) {
                    isUsernameFocused = false
                    isDisplayNameFocused = false
                    viewModel.nextStep()
                }
            }
            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
            .padding(.top, LayoutTokens.spacingM)
            .padding(.bottom, LayoutTokens.spacingXXL)
        }
        .scrollDismissesKeyboard(.immediately)
        .onAppear {
            if viewModel.username.isEmpty {
                isUsernameFocused = true
            }
        }
    }

    private var strokeColor: Color {
        if !viewModel.username.isEmpty {
            return viewModel.isUsernameValid
                ? Color.CrestSemantic.success.opacity(0.65)
                : Color.CrestSemantic.warning.opacity(0.7)
        }
        return isUsernameFocused ? Color.CrestAccent.primary.opacity(0.65) : Color.CrestBorder.default
    }
}
