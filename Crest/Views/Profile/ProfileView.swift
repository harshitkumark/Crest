//
//  ProfileView.swift
//  Crest
//
//  Profile Tab: Horizontal Athlete Pass, Tier Progression, 2x2 Bento Stats,
//  Achievements Showcase Grid, and Account Navigation.
//

import SwiftUI

private enum ProfileModalSheet: Identifiable {
    case notifications
    case settings

    var id: Int { hashValue }
}

public struct ProfileView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel: ProfileViewModel
    @State private var activeModalSheet: ProfileModalSheet?
    #if DEBUG
    private let initialShowNotifications: Bool
    private let initialShowSettings: Bool
    #endif
    private let container: AppContainerProtocol

    public init(
        container: AppContainerProtocol = AppContainer.mock,
        initialShowNotifications: Bool = false,
        initialShowSettings: Bool = false
    ) {
        self.container = container
        _viewModel = StateObject(wrappedValue: ProfileViewModel(container: container))
        #if DEBUG
        self.initialShowNotifications = initialShowNotifications
        self.initialShowSettings = initialShowSettings
        #endif
    }

    public var body: some View {
        NavigationStack {
            ZStack {
                Color.CrestBackground.primary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CrestSpacing.lg) {
                        // 1. Top Header with Notifications & Settings
                        HStack(alignment: .center) {
                            Text("Profile")
                                .font(Font.Crest.titleLarge)
                                .foregroundStyle(Color.CrestText.primary)

                            Spacer()

                            HStack(spacing: CrestSpacing.sm) {
                                HeaderCircleButton(
                                    icon: "bell.badge",
                                    accessibilityLabel: "Notification Settings"
                                ) {
                                    activeModalSheet = .notifications
                                }

                                HeaderCircleButton(
                                    icon: "gearshape.fill",
                                    accessibilityLabel: "App Settings"
                                ) {
                                    activeModalSheet = .settings
                                }
                            }
                        }
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        .padding(.top, CrestSpacing.sm)

                        // 2. Athlete Pass Identity Card
                        ProfileHeroCard(viewModel: viewModel)
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 3. 2x2 Stats Bento Grid
                        ProfileStatsGrid(viewModel: viewModel)
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 4. Achievements Showcase
                        AchievementsShowcaseSection(viewModel: viewModel)
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 5. Unified Account Actions
                        ProfileAccountSection(
                            appState: appState,
                            onOpenNotifications: { activeModalSheet = .notifications },
                            onOpenSettings: { activeModalSheet = .settings }
                        )
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        Spacer(minLength: CrestSpacing.xl)
                    }
                    .padding(.bottom, CrestSpacing.xl)
                }
                .refreshable {
                    await viewModel.loadProfile()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .task {
                await viewModel.loadProfile()
                #if DEBUG
                if initialShowNotifications && activeModalSheet == nil {
                    try? await Task.sleep(nanoseconds: 250_000_000)
                    activeModalSheet = .notifications
                } else if initialShowSettings && activeModalSheet == nil {
                    try? await Task.sleep(nanoseconds: 250_000_000)
                    activeModalSheet = .settings
                }
                #endif
            }
            .sheet(item: $viewModel.selectedAchievement) { achievement in
                AchievementDetailSheet(achievement: achievement) {
                    viewModel.dismissAchievementDetail()
                }
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
            .sheet(item: $activeModalSheet) { sheet in
                switch sheet {
                case .notifications:
                    NotificationPreferencesView()
                case .settings:
                    SettingsView(container: container)
                }
            }
        }
    }
}

private struct HeaderCircleButton: View {
    let icon: String
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color.CrestBackground.secondary)
                    .frame(width: 38, height: 38)
                    .overlay(
                        Circle().strokeBorder(CrestGradient.specularBorder, lineWidth: 1)
                    )

                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.CrestText.primary)
            }
        }
        .buttonStyle(CrestPressableButtonStyle())
        .accessibilityLabel(accessibilityLabel)
    }
}

// MARK: - 1. Athlete Pass Card
private struct ProfileHeroCard: View {
    @ObservedObject var viewModel: ProfileViewModel

    var body: some View {
        VStack(spacing: CrestSpacing.lg) {
            HStack(spacing: CrestSpacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous)
                        .fill(Color.CrestAccent.primaryMuted)
                        .frame(width: 68, height: 68)
                        .overlay(
                            RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous)
                                .strokeBorder(viewModel.rankTier.tierColor.opacity(0.7), lineWidth: 1.5)
                        )

                    Image(systemName: CrestIconCatalog.avatarIcon(for: viewModel.profile?.avatarPreset))
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(viewModel.rankTier.tierColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(viewModel.profile?.displayName ?? viewModel.profile?.title ?? "Athlete")
                        .font(Font.Crest.titleSmall)
                        .foregroundStyle(Color.CrestText.primary)
                        .lineLimit(1)

                    HStack(spacing: 5) {
                        Text("@\(viewModel.profile?.username ?? "athlete")")
                        if let city = viewModel.profile?.cityName {
                            Text("• \(city)")
                        }
                    }
                    .font(Font.Crest.caption)
                    .foregroundStyle(Color.CrestText.secondary)
                    .lineLimit(1)

                    HStack(spacing: 5) {
                        Image(systemName: viewModel.rankTier.iconName)
                            .font(.system(size: 10, weight: .bold))
                        Text(viewModel.rankTier.rawValue)
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(viewModel.rankTier.tierColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(viewModel.rankTier.tierColor.opacity(0.14))
                    .clipShape(Capsule())
                    .padding(.top, 4)
                }

                Spacer(minLength: 0)
            }

            // Clean Tier Progress Bar
            VStack(spacing: 6) {
                HStack {
                    Text("\(viewModel.totalCP.formatted()) CP")
                        .font(Font.Crest.telemetry)
                        .monospacedDigit()
                        .foregroundStyle(Color.CrestText.primary)

                    Spacer()

                    if let delta = viewModel.cpToNextTier, let next = viewModel.rankTier.nextTierThreshold {
                        Text("\(delta.formatted()) CP to \(next.formatted())")
                            .font(Font.Crest.telemetry)
                            .monospacedDigit()
                            .foregroundStyle(Color.CrestText.secondary)
                    } else {
                        Text("MAX TIER")
                            .font(Font.Crest.telemetry)
                            .foregroundStyle(Color.CrestAccent.soft)
                    }
                }

                CrestProgressBar(
                    progress: viewModel.tierProgressRatio,
                    height: 5,
                    fillOverride: LinearGradient(
                        colors: [viewModel.rankTier.tierColor, Color.CrestAccent.soft],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            }
        }
        .padding(CrestSpacing.lg)
        .background(
            LinearGradient(
                colors: [
                    Color.CrestAccent.primary.opacity(0.11),
                    Color.CrestBackground.secondary
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: CrestRadius.xl, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: CrestRadius.xl, style: .continuous)
                .strokeBorder(Color.CrestAccent.primary.opacity(0.28), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(viewModel.profile?.displayName ?? "Athlete"), \(viewModel.rankTier.rawValue), \(viewModel.totalCP) Total CP")
    }
}

// MARK: - 2. 2x2 Bento Stats Grid
private struct ProfileStatsGrid: View {
    @ObservedObject var viewModel: ProfileViewModel

    var body: some View {
        VStack(spacing: CrestSpacing.md) {
            HStack(spacing: CrestSpacing.md) {
                StatTile(
                    icon: "bolt.fill",
                    value: "\(viewModel.totalCP.formatted()) CP",
                    label: "Lifetime Score",
                    valueColor: Color.CrestAccent.soft
                )

                StatTile(
                    icon: "flame.fill",
                    value: "\(viewModel.streak.currentStreak)d",
                    label: "Current Streak",
                    valueColor: Color.CrestAccent.primary
                )
            }

            HStack(spacing: CrestSpacing.md) {
                StatTile(
                    icon: "trophy.fill",
                    value: "\(viewModel.streak.longestStreak)d",
                    label: "Best Streak",
                    valueColor: Color.CrestRank.gold
                )

                StatTile(
                    icon: "rosette",
                    value: "\(viewModel.unlockedCount) / \(viewModel.achievements.count)",
                    label: "Achievements",
                    valueColor: Color.CrestText.secondary
                )
            }
        }
    }
}

// MARK: - 3. Achievements Showcase
private struct AchievementsShowcaseSection: View {
    @ObservedObject var viewModel: ProfileViewModel

    private let columns = [
        GridItem(.flexible(), spacing: CrestSpacing.md),
        GridItem(.flexible(), spacing: CrestSpacing.md)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: CrestSpacing.md) {
            CrestSectionHeader(
                "Achievements",
                trailingText: "\(viewModel.unlockedCount) UNLOCKED",
                trailingColor: Color.CrestAccent.soft
            )

            // Underlined Filter Strip
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: CrestSpacing.lg) {
                        ForEach(AchievementCategoryFilter.allCases) { filter in
                            let isSelected = (filter == viewModel.selectedFilter)

                            Button {
                                viewModel.setFilter(filter)
                            } label: {
                                VStack(spacing: 7) {
                                    Text(filter.title)
                                        .font(Font.Crest.caption.weight(.semibold))
                                        .foregroundStyle(isSelected ? Color.CrestAccent.soft : Color.CrestText.secondary)

                                    Rectangle()
                                        .fill(isSelected ? Color.CrestAccent.primary : Color.clear)
                                        .frame(height: 2)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Divider().background(Color.CrestBorder.subtle)
            }

            LazyVGrid(columns: columns, spacing: CrestSpacing.md) {
                ForEach(viewModel.filteredAchievements) { achievement in
                    AchievementCard(achievement: achievement) {
                        viewModel.selectAchievement(achievement)
                    }
                }
            }
        }
    }
}

private struct AchievementCard: View {
    let achievement: Achievement
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: CrestSpacing.sm) {
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: CrestRadius.sm, style: .continuous)
                            .fill(achievement.isUnlocked ? Color.CrestAccent.primaryMuted : Color.CrestBackground.tertiary)
                            .frame(width: 34, height: 34)
                            .overlay(
                                RoundedRectangle(cornerRadius: CrestRadius.sm, style: .continuous)
                                    .strokeBorder(
                                        achievement.isUnlocked ? achievement.tierColor.opacity(0.45) : Color.CrestBorder.subtle,
                                        lineWidth: 1
                                    )
                            )

                        Image(systemName: achievement.isUnlocked ? achievement.iconName : "lock.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(achievement.isUnlocked ? achievement.tierColor : Color.CrestText.tertiary)
                    }

                    Spacer()

                    Text("+\(achievement.rewardCP) CP")
                        .font(Font.Crest.telemetry)
                        .foregroundStyle(achievement.isUnlocked ? Color.CrestAccent.soft : Color.CrestText.tertiary)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(achievement.displayName)
                        .font(Font.Crest.caption.weight(.semibold))
                        .foregroundStyle(achievement.isUnlocked ? Color.CrestText.primary : Color.CrestText.secondary)
                        .lineLimit(1)

                    Text("\(achievement.tier.capitalized) Tier")
                        .font(Font.Crest.captionSmall)
                        .foregroundStyle(Color.CrestText.tertiary)
                }
            }
            .padding(CrestSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .crestCardStyle(
                cornerRadius: CrestRadius.lg,
                isElevated: achievement.isUnlocked
            )
            .opacity(achievement.isUnlocked ? 1.0 : 0.65)
        }
        .buttonStyle(CrestPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(achievement.displayName), \(achievement.tier) tier badge, \(achievement.isUnlocked ? "unlocked" : "locked"), reward \(achievement.rewardCP) CP")
    }
}

// MARK: - Achievement Detail Sheet
private struct AchievementDetailSheet: View {
    let achievement: Achievement
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: CrestSpacing.lg) {
                ZStack {
                    Circle()
                        .fill(achievement.isUnlocked ? achievement.tierColor.opacity(0.16) : Color.CrestBackground.tertiary)
                        .frame(width: 84, height: 84)

                    Image(systemName: achievement.iconName)
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(achievement.isUnlocked ? achievement.tierColor : Color.CrestText.tertiary)
                }
                .overlay(
                    Circle()
                        .strokeBorder(achievement.isUnlocked ? achievement.tierColor.opacity(0.8) : Color.CrestBorder.default, lineWidth: 2)
                )
                .padding(.top, CrestSpacing.md)

                VStack(spacing: 6) {
                    Text("\(achievement.tier.uppercased()) BADGE")
                        .font(Font.Crest.telemetry)
                        .foregroundStyle(achievement.tierColor)

                    Text(achievement.displayName)
                        .font(Font.Crest.titleSmall)
                        .foregroundStyle(Color.CrestText.primary)

                    if let desc = achievement.description {
                        Text(desc)
                            .font(Font.Crest.bodySmall)
                            .foregroundStyle(Color.CrestText.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                    }
                }

                HStack(spacing: CrestSpacing.md) {
                    StatTile(
                        icon: "trophy.fill",
                        value: "+\(achievement.rewardCP) CP",
                        label: "Reward",
                        valueColor: Color.CrestRank.gold
                    )

                    StatTile(
                        icon: achievement.isUnlocked ? "checkmark.circle.fill" : "lock.fill",
                        value: achievement.isUnlocked ? "Unlocked" : "Locked",
                        label: "Status",
                        valueColor: achievement.isUnlocked ? Color.CrestSemantic.success : Color.CrestText.tertiary
                    )
                }
                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                Spacer()

                PrimaryButton("Done") {
                    onClose()
                }
                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                .padding(.bottom, CrestSpacing.md)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.CrestBackground.primary.ignoresSafeArea())
            .navigationTitle("Achievement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", action: onClose)
                        .foregroundStyle(Color.CrestAccent.soft)
                }
            }
        }
    }
}

// MARK: - 4. Unified Account Actions
private struct ProfileAccountSection: View {
    @ObservedObject var appState: AppState
    let onOpenNotifications: () -> Void
    let onOpenSettings: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: CrestSpacing.md) {
            CrestSectionHeader("Account")

            CrestGroupedSurface {
                AccountRowButton(
                    icon: "gearshape.fill",
                    title: "Settings & Privacy",
                    action: onOpenSettings
                )
                .accessibilityLabel("Open Settings and Privacy")

                Divider()
                    .background(Color.CrestBorder.subtle)
                    .padding(.leading, 48)

                AccountRowButton(
                    icon: "bell.badge.fill",
                    title: "Push Notifications",
                    action: onOpenNotifications
                )
                .accessibilityLabel("Open Push Notification Preferences")
            }

            Button(role: .destructive) {
                Task {
                    await appState.signOut()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Sign Out")
                }
                .font(Font.Crest.bodySmall.weight(.semibold))
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .background(Color.CrestSemantic.error.opacity(0.10))
                .foregroundStyle(Color.CrestSemantic.error)
                .clipShape(RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous)
                        .strokeBorder(Color.CrestSemantic.error.opacity(0.28), lineWidth: 1)
                )
            }
            .buttonStyle(CrestPressableButtonStyle())

            Text("Crest iOS • v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0") (Build \(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"))")
                .font(Font.Crest.captionSmall)
                .foregroundStyle(Color.CrestText.tertiary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}

private struct AccountRowButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: CrestSpacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.CrestAccent.soft)
                    .frame(width: 24)

                Text(title)
                    .font(Font.Crest.bodySmall.weight(.semibold))
                    .foregroundStyle(Color.CrestText.primary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.CrestText.tertiary)
            }
            .padding(.horizontal, CrestSpacing.lg)
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ProfileView()
        .environmentObject(AppState())
        .preferredColorScheme(.dark)
}
