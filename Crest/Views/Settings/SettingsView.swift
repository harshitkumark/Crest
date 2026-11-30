//
//  SettingsView.swift
//  Crest
//
//  Settings, Profile Editing, City Cooldown, Habit Management,
//  and GDPR Data Export & Account Deletion.
//

import SwiftUI

public struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss

    public init(container: AppContainerProtocol = AppContainer.mock) {
        _viewModel = StateObject(wrappedValue: SettingsViewModel(container: container))
    }

    public var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: CrestSpacing.lg) {
                        if let msg = viewModel.successMessage {
                            FeedbackBanner(message: msg, isSuccess: true) {
                                viewModel.successMessage = nil
                            }
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        }

                        if let err = viewModel.errorMessage {
                            FeedbackBanner(message: err, isSuccess: false) {
                                viewModel.errorMessage = nil
                            }
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        }

                        // 1. Profile Details & Avatar
                        ProfileEditSection(viewModel: viewModel)
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 2. City & 30-Day Cooldown
                        CitySelectionSection(viewModel: viewModel)
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 3. Daily Habits Selection
                        HabitsSelectionSection(viewModel: viewModel)
                            .id("habits_section")
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 4. Push Notifications Navigation Link
                        NavigationLink {
                            NotificationPreferencesView()
                        } label: {
                            CrestCard(padding: CrestSpacing.lg) {
                                HStack(spacing: CrestSpacing.md) {
                                    Image(systemName: "bell.badge.fill")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(Color.CrestAccent.soft)
                                        .frame(width: 24)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Push Notifications")
                                            .font(Font.Crest.bodySmall.weight(.semibold))
                                            .foregroundStyle(Color.CrestText.primary)

                                        Text("Manage overtake alerts & streak reminders")
                                            .font(Font.Crest.captionSmall)
                                            .foregroundStyle(Color.CrestText.secondary)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(Color.CrestText.tertiary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 5. Privacy & Data (GDPR)
                        PrivacySection(viewModel: viewModel)
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 6. Legal & App Version
                        LegalSection()
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        Spacer(minLength: 40)
                    }
                    .padding(.vertical, CrestSpacing.md)
                }
                .onChange(of: viewModel.habits.count) { _, count in
                    #if DEBUG
                    if appState.debugScreenshotRoute == .settings && count > 0 {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            proxy.scrollTo("habits_section", anchor: .top)
                        }
                    }
                    #endif
                }
            }
            .background(Color.CrestBackground.primary.ignoresSafeArea())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.CrestBackground.primary, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(Font.Crest.bodySmall.weight(.semibold))
                    .foregroundStyle(Color.CrestAccent.soft)
                }
            }
            .task {
                await viewModel.loadSettings()
            }
            .sheet(isPresented: $viewModel.showExportShareSheet) {
                if let export = viewModel.exportFile {
                    ActivityShareSheet(activityItems: [export.jsonString])
                }
            }
            .alert("Request Account Deletion?", isPresented: $viewModel.showDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete My Account", role: .destructive) {
                    Task {
                        await viewModel.requestAccountDeletion()
                        await appState.signOut()
                        dismiss()
                    }
                }
            } message: {
                Text("Your account will enter a 30-day grace period. During this period, your profile and leaderboard stats are frozen. You can log back in at any time to cancel.")
            }
        }
    }
}

// MARK: - 1. Profile Edit Section
private struct ProfileEditSection: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: CrestSpacing.sm) {
            CrestSectionHeader("Profile Details")

            CrestCard(padding: CrestSpacing.lg) {
                VStack(alignment: .leading, spacing: CrestSpacing.md) {
                    Text("Avatar Crest")
                        .font(Font.Crest.caption)
                        .foregroundStyle(Color.CrestText.secondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: CrestSpacing.md) {
                            ForEach(AvatarPreset.availablePresets) { preset in
                                let isSelected = viewModel.selectedAvatarPreset == preset.id
                                Button {
                                    viewModel.selectedAvatarPreset = preset.id
                                    HapticManager.selection()
                                } label: {
                                    VStack(spacing: 6) {
                                        ZStack {
                                            Circle()
                                                .fill(isSelected ? Color.CrestAccent.primaryMuted : Color.CrestBackground.tertiary)
                                                .frame(width: 48, height: 48)

                                            Image(systemName: preset.iconName)
                                                .font(.system(size: 20, weight: .semibold))
                                                .foregroundStyle(isSelected ? Color.CrestAccent.soft : Color.CrestText.secondary)
                                        }
                                        .overlay(
                                            Circle()
                                                .strokeBorder(
                                                    isSelected ? Color.CrestAccent.primary.opacity(0.75) : Color.clear,
                                                    lineWidth: 1.5
                                                )
                                        )

                                        Text(preset.displayName)
                                            .font(Font.Crest.captionSmall)
                                            .foregroundStyle(isSelected ? Color.CrestText.primary : Color.CrestText.tertiary)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 2)
                    }

                    Divider().background(Color.CrestBorder.subtle)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Display Name")
                            .font(Font.Crest.caption)
                            .foregroundStyle(Color.CrestText.secondary)

                        TextField("Display Name", text: $viewModel.displayName)
                            .font(Font.Crest.body)
                            .foregroundStyle(Color.CrestText.primary)
                            .padding(.horizontal, CrestSpacing.md)
                            .frame(minHeight: 46)
                            .background(Color.CrestBackground.tertiary)
                            .clipShape(RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous)
                                    .strokeBorder(Color.CrestBorder.default, lineWidth: 1)
                            )
                    }

                    PrimaryButton(
                        "Save Profile Details",
                        icon: "checkmark",
                        tone: .bone,
                        isLoading: viewModel.isSavingProfile
                    ) {
                        Task {
                            await viewModel.saveProfile()
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 2. City Selection Section
private struct CitySelectionSection: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: CrestSpacing.sm) {
            CrestSectionHeader("League & City")

            CrestCard(padding: CrestSpacing.lg) {
                VStack(alignment: .leading, spacing: CrestSpacing.md) {
                    HStack(spacing: 8) {
                        Image(systemName: viewModel.cityCooldown.canChangeCity ? "checkmark.seal.fill" : "lock.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(
                                viewModel.cityCooldown.canChangeCity ? Color.CrestSemantic.success : Color.CrestSemantic.warning
                            )

                        Text(
                            viewModel.cityCooldown.canChangeCity
                                ? "City change eligible (30-day cooldown resets upon change)"
                                : "Cooldown active: next change in \(viewModel.cityCooldown.cooldownDaysRemaining) days"
                        )
                        .font(Font.Crest.caption)
                        .foregroundStyle(
                            viewModel.cityCooldown.canChangeCity ? Color.CrestSemantic.success : Color.CrestSemantic.warning
                        )

                        Spacer()
                    }
                    .padding(CrestSpacing.sm)
                    .background(
                        (viewModel.cityCooldown.canChangeCity ? Color.CrestSemantic.success : Color.CrestSemantic.warning)
                            .opacity(0.08)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: CrestRadius.sm, style: .continuous))

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Current City Leaderboard")
                            .font(Font.Crest.caption)
                            .foregroundStyle(Color.CrestText.secondary)

                        Menu {
                            ForEach(viewModel.cities) { city in
                                Button {
                                    Task {
                                        await viewModel.changeCity(newCityId: city.id)
                                    }
                                } label: {
                                    HStack {
                                        Text("\(city.name), \(city.country)")
                                        if city.id == viewModel.selectedCityId {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundStyle(Color.CrestAccent.soft)

                                Text(
                                    viewModel.cities.first(where: { $0.id == viewModel.selectedCityId })?.name ?? "Select City"
                                )
                                .font(Font.Crest.headline)
                                .foregroundStyle(Color.CrestText.primary)

                                Spacer()

                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color.CrestText.tertiary)
                            }
                            .padding(.horizontal, CrestSpacing.md)
                            .frame(minHeight: 46)
                            .background(Color.CrestBackground.tertiary)
                            .clipShape(RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous)
                                    .strokeBorder(Color.CrestBorder.default, lineWidth: 1)
                            )
                        }
                        .disabled(!viewModel.cityCooldown.canChangeCity || viewModel.isSavingCity)
                        .opacity(viewModel.cityCooldown.canChangeCity ? 1.0 : 0.6)
                    }
                }
            }
        }
    }
}

// MARK: - 3. Habits Selection Section
private struct HabitsSelectionSection: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: CrestSpacing.sm) {
            CrestSectionHeader(
                "Daily Disciplines",
                trailingText: "\(viewModel.selectedHabitIds.count)/\(viewModel.habits.count) • MIN 3",
                trailingColor: viewModel.selectedHabitIds.count >= 3 ? Color.CrestAccent.soft : Color.CrestSemantic.error
            )

            CrestGroupedSurface {
                ForEach(Array(viewModel.habits.enumerated()), id: \.element.id) { index, habit in
                    if index > 0 {
                        Divider()
                            .background(Color.CrestBorder.subtle)
                            .padding(.leading, 52)
                    }
                    Button {
                        viewModel.toggleHabit(id: habit.id)
                    } label: {
                        let isSelected = viewModel.selectedHabitIds.contains(habit.id)
                        HStack(spacing: CrestSpacing.md) {
                            Image(systemName: CrestIconCatalog.habitIcon(for: habit.key))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(isSelected ? Color.CrestAccent.soft : Color.CrestText.secondary)
                                .frame(width: 24)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(habit.displayName)
                                    .font(Font.Crest.bodySmall.weight(.semibold))
                                    .foregroundStyle(Color.CrestText.primary)

                                Text("Cap: \(habit.dailyCPCap) CP/\(habit.unit)")
                                    .font(Font.Crest.captionSmall)
                                    .foregroundStyle(Color.CrestText.tertiary)
                            }

                            Spacer()

                            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(isSelected ? Color.CrestSemantic.success : Color.CrestText.tertiary)
                        }
                        .padding(.horizontal, CrestSpacing.lg)
                        .padding(.vertical, 13)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                Divider().background(Color.CrestBorder.subtle)

                PrimaryButton(
                    "Update Active Habits",
                    icon: "checkmark",
                    tone: .bone,
                    isLoading: viewModel.isSavingHabits,
                    isEnabled: viewModel.selectedHabitIds.count >= 3
                ) {
                    Task {
                        await viewModel.saveHabits()
                    }
                }
                .padding(CrestSpacing.md)
            }
        }
    }
}

// MARK: - 5. Privacy & Data (GDPR) Section
private struct PrivacySection: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: CrestSpacing.sm) {
            CrestSectionHeader("Data & Privacy (GDPR)")

            CrestGroupedSurface {
                Button {
                    Task {
                        await viewModel.exportData()
                    }
                } label: {
                    HStack(spacing: CrestSpacing.md) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.CrestAccent.soft)
                            .frame(width: 24)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Export My Data")
                                .font(Font.Crest.bodySmall.weight(.semibold))
                                .foregroundStyle(Color.CrestText.primary)

                            Text("Download archive of activities, CP ledger, and profile in JSON")
                                .font(Font.Crest.captionSmall)
                                .foregroundStyle(Color.CrestText.secondary)
                        }

                        Spacer()

                        if viewModel.isExportingData {
                            ProgressView()
                                .tint(Color.CrestAccent.primary)
                        } else {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Color.CrestText.tertiary)
                        }
                    }
                    .padding(.horizontal, CrestSpacing.lg)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isExportingData)

                Divider()
                    .background(Color.CrestBorder.subtle)
                    .padding(.leading, 52)

                Button {
                    viewModel.showDeleteAlert = true
                } label: {
                    HStack(spacing: CrestSpacing.md) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.CrestSemantic.error)
                            .frame(width: 24)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Delete Account")
                                .font(Font.Crest.bodySmall.weight(.semibold))
                                .foregroundStyle(Color.CrestSemantic.error)

                            Text("30-day grace period before irrevocable purge.")
                                .font(Font.Crest.captionSmall)
                                .foregroundStyle(Color.CrestText.secondary)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.CrestSemantic.error.opacity(0.6))
                    }
                    .padding(.horizontal, CrestSpacing.lg)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - 6. Legal & App Version Section
private struct LegalSection: View {
    var body: some View {
        VStack(spacing: CrestSpacing.sm) {
            HStack(spacing: CrestSpacing.lg) {
                Link("Privacy Policy", destination: URL(string: "https://crest.app/privacy")!)
                    .font(Font.Crest.caption)
                    .foregroundStyle(Color.CrestAccent.soft)

                Text("•")
                    .foregroundStyle(Color.CrestText.tertiary)

                Link("Terms of Service", destination: URL(string: "https://crest.app/terms")!)
                    .font(Font.Crest.caption)
                    .foregroundStyle(Color.CrestAccent.soft)
            }
            .padding(.top, CrestSpacing.xs)

            Text("Crest iOS • v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0") (Build \(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"))")
                .font(Font.Crest.captionSmall)
                .foregroundStyle(Color.CrestText.tertiary)
        }
    }
}

// MARK: - Feedback Banner
private struct FeedbackBanner: View {
    let message: String
    let isSuccess: Bool
    let onDismiss: () -> Void

    var body: some View {
        let color = isSuccess ? Color.CrestSemantic.success : Color.CrestSemantic.error
        HStack(spacing: CrestSpacing.md) {
            Image(systemName: isSuccess ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(color)

            Text(message)
                .font(Font.Crest.caption.weight(.semibold))
                .foregroundStyle(Color.CrestText.primary)

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.CrestText.tertiary)
            }
        }
        .padding(CrestSpacing.md)
        .background(color.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous)
                .strokeBorder(color.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - UIKit Activity Share Sheet
public struct ActivityShareSheet: UIViewControllerRepresentable {
    public let activityItems: [Any]

    public func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    public func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
        .preferredColorScheme(.dark)
}
