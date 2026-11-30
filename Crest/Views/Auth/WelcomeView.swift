//
//  WelcomeView.swift
//  Crest
//
//  Welcome & Sign-in screen with matte obsidian canvas, subtle topographic elevation lines,
//  custom sliding mode control, Email + Password auth, and Sign in with Apple.
//

import SwiftUI
import AuthenticationServices

public struct WelcomeView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel: AuthViewModel

    @State private var authMode: AuthMode = .signUp
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showPassword: Bool = false
    @FocusState private var focusedField: Field?

    private enum AuthMode: String, CaseIterable, Identifiable, Hashable {
        case signUp = "Create Account"
        case signIn = "Sign In"

        var id: String { rawValue }
    }

    private enum Field {
        case email
        case password
    }

    public init(container: AppContainerProtocol = AppContainer.mock) {
        self._viewModel = StateObject(wrappedValue: AuthViewModel(container: container))
    }

    public init(viewModel: AuthViewModel) {
        self._viewModel = StateObject(wrappedValue: viewModel)
    }

    private var isSignUpMode: Bool {
        authMode == .signUp
    }

    private var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSubmitEmail: Bool {
        trimmedEmail.contains("@") && trimmedEmail.contains(".") && password.count >= 6
    }

    public var body: some View {
        ZStack(alignment: .top) {
            Color.CrestBackground.primary
                .ignoresSafeArea()

            CrestTopographicBackdrop(accentOpacity: 0.08)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: CrestSpacing.xl) {
                    // Editorial Brand Header
                    VStack(alignment: .leading, spacing: CrestSpacing.lg) {
                        HStack {
                            HStack(spacing: CrestSpacing.sm) {
                                CrestBrandMark(size: 24)
                                Text("CREST")
                                    .font(Font.Crest.telemetry)
                                    .tracking(3.5)
                                    .foregroundStyle(Color.CrestText.primary)
                            }

                            Spacer()

                            Text("SEASON 01")
                                .font(Font.Crest.telemetry)
                                .foregroundStyle(Color.CrestText.secondary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.CrestBackground.secondary)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .strokeBorder(Color.CrestBorder.default, lineWidth: 1)
                                )
                        }

                        VStack(alignment: .leading, spacing: CrestSpacing.xs) {
                            Text("Own\nyour city.")
                                .font(Font.Crest.titleLarge)
                                .foregroundStyle(Color.CrestText.primary)
                                .lineSpacing(-2)

                            Text("Your city is watching. Compete daily, earn CP, climb the ranks.")
                                .font(Font.Crest.bodySmall)
                                .foregroundStyle(Color.CrestText.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.top, CrestSpacing.lg)

                    // Mode Switcher (Custom sliding capsule)
                    CrestSegmentedControl(
                        options: AuthMode.allCases,
                        selection: $authMode,
                        title: { $0.rawValue }
                    )

                    // Email & Password Form
                    VStack(spacing: CrestSpacing.md) {
                        // Email Field
                        HStack(spacing: CrestSpacing.sm) {
                            Image(systemName: "envelope")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(focusedField == .email ? Color.CrestAccent.soft : Color.CrestText.secondary)
                                .frame(width: 20)
                                .accessibilityHidden(true)

                            TextField("Email address", text: $email)
                                .font(Font.Crest.body)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .textContentType(.emailAddress)
                                .autocorrectionDisabled()
                                .foregroundStyle(Color.CrestText.primary)
                                .focused($focusedField, equals: .email)
                                .submitLabel(.next)
                                .onSubmit { focusedField = .password }
                                .accessibilityLabel("Email address")
                        }
                        .padding(.horizontal, CrestSpacing.md)
                        .frame(minHeight: 50)
                        .background(Color.CrestBackground.secondary)
                        .clipShape(RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous)
                                .strokeBorder(
                                    focusedField == .email ? Color.CrestAccent.primary.opacity(0.65) : Color.CrestBorder.default,
                                    lineWidth: 1
                                )
                        )

                        // Password Field
                        HStack(spacing: CrestSpacing.sm) {
                            Image(systemName: "lock")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(focusedField == .password ? Color.CrestAccent.soft : Color.CrestText.secondary)
                                .frame(width: 20)
                                .accessibilityHidden(true)

                            Group {
                                if showPassword {
                                    TextField("Password (min 6 characters)", text: $password)
                                } else {
                                    SecureField("Password (min 6 characters)", text: $password)
                                }
                            }
                            .font(Font.Crest.body)
                            .textInputAutocapitalization(.never)
                            .textContentType(isSignUpMode ? .newPassword : .password)
                            .autocorrectionDisabled()
                            .foregroundStyle(Color.CrestText.primary)
                            .focused($focusedField, equals: .password)
                            .submitLabel(.go)
                            .onSubmit(submitEmail)
                            .accessibilityLabel("Password")

                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash" : "eye")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(Color.CrestText.secondary)
                                    .frame(width: 32, height: 32)
                            }
                            .accessibilityLabel(showPassword ? "Hide password" : "Show password")
                        }
                        .padding(.horizontal, CrestSpacing.md)
                        .frame(minHeight: 50)
                        .background(Color.CrestBackground.secondary)
                        .clipShape(RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous)
                                .strokeBorder(
                                    focusedField == .password ? Color.CrestAccent.primary.opacity(0.65) : Color.CrestBorder.default,
                                    lineWidth: 1
                                )
                        )

                        if isSignUpMode && !password.isEmpty && password.count < 6 {
                            Text("Use at least 6 characters for your password.")
                                .font(Font.Crest.captionSmall)
                                .foregroundStyle(Color.CrestSemantic.warning)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        PrimaryButton(
                            isSignUpMode ? "Create Account" : "Sign In",
                            icon: isSignUpMode ? "arrow.right" : "arrow.right",
                            tone: .bone,
                            isLoading: viewModel.isLoading,
                            isEnabled: canSubmitEmail
                        ) {
                            submitEmail()
                        }
                        .padding(.top, CrestSpacing.xs)
                    }

                    // Divider
                    HStack(spacing: CrestSpacing.md) {
                        Rectangle()
                            .fill(Color.CrestBorder.subtle)
                            .frame(height: 1)
                        Text("or")
                            .font(Font.Crest.caption)
                            .foregroundStyle(Color.CrestText.tertiary)
                        Rectangle()
                            .fill(Color.CrestBorder.subtle)
                            .frame(height: 1)
                    }

                    // Sign in with Apple
                    SignInWithAppleButton(
                        .signIn,
                        onRequest: viewModel.configureAppleRequest,
                        onCompletion: { result in
                            viewModel.handleAppleCompletion(result, appState: appState)
                        }
                    )
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous)
                            .strokeBorder(CrestGradient.specularBorder, lineWidth: 1)
                    )
                    .disabled(viewModel.isLoading)

                    Text("By continuing, you agree to our Terms of Service and Privacy Policy.")
                        .font(Font.Crest.captionSmall)
                        .foregroundStyle(Color.CrestText.tertiary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, CrestSpacing.lg)
                }
                .padding(.horizontal, CrestSpacing.lg)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .alert(
            (viewModel.errorMessage?.contains("Account created!") == true) ? "Check Your Email" : "Sign In Failed",
            isPresented: $viewModel.showError
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "An unexpected error occurred.")
        }
    }

    private func submitEmail() {
        guard canSubmitEmail, !viewModel.isLoading else { return }
        focusedField = nil
        viewModel.submitEmailAuth(
            email: email,
            password: password,
            isSignUp: isSignUpMode,
            appState: appState
        )
    }
}

#Preview {
    WelcomeView()
        .environmentObject(AppState())
        .preferredColorScheme(.dark)
}
