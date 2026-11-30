//
//  HomeView.swift
//  Crest
//
//  Home dashboard cockpit: open sports-instrument CP dial, thermal effort states,
//  split telemetry, rival chase strip, grouped daily disciplines, and active quest.
//

import SwiftUI

public struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel: HomeViewModel

    public init(container: AppContainerProtocol = AppContainer.mock) {
        _viewModel = StateObject(wrappedValue: HomeViewModel(container: container))
    }

    public var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color.CrestBackground.primary.ignoresSafeArea()

                // Subtle thermal radial ambient spotlight behind the dial
                RadialGradient(
                    colors: [
                        (viewModel.goalProgressRatio >= 1.0 ? Color.CrestSemantic.success : Color.CrestAccent.primary)
                            .opacity(viewModel.todayCP > 0 ? 0.08 : 0.03),
                        Color.clear
                    ],
                    center: UnitPoint(x: 0.5, y: 0.18),
                    startRadius: 16,
                    endRadius: 240
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CrestSpacing.md) {
                        // 1. Unified Clean Top Header
                        HomeTopBar(viewModel: viewModel) {
                            appState.selectedTab = .profile
                        }
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        .padding(.top, CrestSpacing.xs)

                        // 2. Open Telemetry CP Dial & Split Strip
                        HomeHeroCockpit(viewModel: viewModel) {
                            appState.selectedTab = .compete
                        }
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 3. Near-Miss Rival Chase Strip
                        if let nudge = viewModel.overtakeNudge {
                            HomeOvertakeNudgeCard(nudge: nudge) {
                                appState.selectedTab = .compete
                            }
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        }

                        // 4. Unified Grouped Daily Disciplines
                        HomeHabitsSection(habits: viewModel.habitProgresses)
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 5. Active Challenge Strip
                        if let challenge = viewModel.activeChallenge {
                            HomeChallengeBanner(challenge: challenge) {
                                appState.selectedTab = .challenges
                            }
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        }

                        Spacer(minLength: CrestSpacing.xl)
                    }
                    .padding(.bottom, CrestSpacing.xl)
                }
                .refreshable {
                    await viewModel.refreshDashboard()
                }
            }
            .onAppear {
                viewModel.profile = appState.activeProfile
                Task {
                    await viewModel.reloadData()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - 1. Top Header
private struct HomeTopBar: View {
    @ObservedObject var viewModel: HomeViewModel
    let onTapAvatar: () -> Void

    private var arenaLabel: String {
        let city = viewModel.profile?.cityName ?? "Crest Arena"
        return "\(city.uppercased()) • TODAY"
    }

    private var personalGreeting: String {
        guard let profile = viewModel.profile else { return "Lock in your daily pace." }
        if let name = profile.displayName, !name.trimmingCharacters(in: .whitespaces).isEmpty {
            let first = name.components(separatedBy: " ").first ?? name
            return "Hey, \(first)"
        }
        return "@\(profile.username)"
    }

    var body: some View {
        HStack(alignment: .center, spacing: CrestSpacing.sm) {
            VStack(alignment: .leading, spacing: 3) {
                Text(arenaLabel)
                    .font(Font.Crest.telemetry)
                    .tracking(1.1)
                    .foregroundStyle(Color.CrestText.secondary)
                    .lineLimit(1)

                Text(personalGreeting)
                    .font(Font.Crest.titleSmall)
                    .foregroundStyle(Color.CrestText.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Text("Lock in your daily pace.")
                    .font(Font.Crest.caption)
                    .foregroundStyle(Color.CrestText.tertiary)
                    .lineLimit(1)
            }

            Spacer(minLength: CrestSpacing.sm)

            HStack(spacing: CrestSpacing.sm) {
                StreakFlameView(streakDays: viewModel.streak.currentStreak)

                Button(action: onTapAvatar) {
                    ZStack {
                        Circle()
                            .fill(Color.CrestBackground.secondary)
                            .frame(width: 38, height: 38)
                            .overlay(
                                Circle()
                                    .strokeBorder(CrestGradient.specularBorder, lineWidth: 1)
                            )

                        Image(systemName: CrestIconCatalog.avatarIcon(for: viewModel.profile?.avatarPreset))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.CrestAccent.soft)
                    }
                }
                .buttonStyle(CrestPressableButtonStyle())
                .accessibilityLabel("Open profile")
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(viewModel.greetingTitle), Lock in your daily pace, \(viewModel.streak.currentStreak) day streak")
    }
}

// MARK: - 2. Open Telemetry CP Dial & Split Strip
private struct HomeHeroCockpit: View {
    @ObservedObject var viewModel: HomeViewModel
    let onTapRank: () -> Void

    private var isGoalHit: Bool {
        viewModel.goalProgressRatio >= 1.0
    }

    private var deltaText: String {
        if isGoalHit {
            return "GOAL HIT • +\(viewModel.cpDeltaToday)"
        } else if viewModel.cpDeltaToday > 0 {
            return "+\(viewModel.cpDeltaToday) TODAY"
        } else {
            return "READY FOR CP"
        }
    }

    var body: some View {
        VStack(spacing: CrestSpacing.sm) {
            ProgressRing(
                progress: viewModel.goalProgressRatio,
                size: 184,
                strokeWidth: 7,
                openGauge: true,
                showTicks: true
            ) {
                VStack(spacing: 4) {
                    Text("CP TODAY")
                        .font(Font.Crest.telemetry)
                        .tracking(1.6)
                        .foregroundStyle(Color.CrestText.secondary)

                    CPCounterView(
                        value: viewModel.todayCP,
                        font: .system(size: 46, weight: .heavy).width(.condensed),
                        color: Color.CrestText.primary
                    )

                    HStack(spacing: 3) {
                        Image(systemName: isGoalHit ? "checkmark" : (viewModel.cpDeltaToday > 0 ? "arrowtriangle.up.fill" : "flame"))
                            .font(.system(size: 8, weight: .bold))
                        Text(deltaText)
                            .font(Font.Crest.telemetry)
                    }
                    .foregroundStyle(
                        isGoalHit
                            ? Color.CrestSemantic.success
                            : (viewModel.cpDeltaToday > 0 ? Color.CrestAccent.soft : Color.CrestText.tertiary)
                    )
                    .padding(.top, 2)
                }
                .padding(.top, 14)
            }

            // 3-Column Unified Split Telemetry Strip
            CrestGroupedSurface(cornerRadius: CrestRadius.lg) {
                HStack(spacing: 0) {
                    TelemetryCell(
                        label: "Daily Goal",
                        value: "\(Int(min(viewModel.goalProgressRatio, 9.99) * 100))%",
                        sublabel: "\(viewModel.todayCP)/\(viewModel.dailyGoalCP)",
                        valueColor: isGoalHit ? Color.CrestSemantic.success : Color.CrestText.primary
                    )

                    VerticalHairline()

                    Button(action: onTapRank) {
                        TelemetryCell(
                            label: "City Rank",
                            value: viewModel.overtakeNudge.map { "#\($0.currentRank)" } ?? "Ranked",
                            sublabel: viewModel.overtakeNudge.map { $0.cityName } ?? "Tap to view",
                            valueColor: Color.CrestAccent.soft
                        )
                    }
                    .buttonStyle(.plain)

                    VerticalHairline()

                    TelemetryCell(
                        label: "Last Sync",
                        value: viewModel.lastSyncDescription == "Not synced yet" ? "Pending" : viewModel.lastSyncDescription,
                        sublabel: "HealthKit",
                        valueColor: Color.CrestText.primary
                    )
                }
                .padding(.vertical, 11)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Today's CP: \(viewModel.todayCP) out of \(viewModel.dailyGoalCP) CP daily goal, plus \(viewModel.cpDeltaToday) CP today. Synced \(viewModel.lastSyncDescription).")
    }
}

private struct TelemetryCell: View {
    let label: String
    let value: String
    let sublabel: String
    let valueColor: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(Font.Crest.captionSmall)
                .foregroundStyle(Color.CrestText.secondary)
                .lineLimit(1)

            Text(value)
                .font(Font.Crest.cpInline)
                .monospacedDigit()
                .foregroundStyle(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(sublabel)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.CrestText.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 4)
    }
}

private struct VerticalHairline: View {
    var body: some View {
        Rectangle()
            .fill(Color.CrestBorder.subtle)
            .frame(width: 1, height: 32)
    }
}

// MARK: - 3. Near-Miss Rival Chase Card
private struct HomeOvertakeNudgeCard: View {
    let nudge: LeaderboardOvertakeNudge
    let action: () -> Void

    private var proximityProgress: Double {
        let ratio = 1.0 - (Double(min(nudge.cpNeededToOvertake, 250)) / 250.0)
        return max(0.18, min(0.92, ratio))
    }

    var body: some View {
        Button(action: action) {
            CrestCard(padding: CrestSpacing.md, isElevated: true) {
                VStack(spacing: CrestSpacing.sm) {
                    HStack(spacing: CrestSpacing.sm) {
                        Image(systemName: "flag.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.CrestAccent.soft)

                        Text("Pass @\(nudge.targetRivalUsername) for #\(max(1, nudge.currentRank - 1))")
                            .font(Font.Crest.bodySmall.weight(.semibold))
                            .foregroundStyle(Color.CrestText.primary)
                            .lineLimit(1)

                        Spacer()

                        Text("\(nudge.cpNeededToOvertake) CP LEFT")
                            .font(Font.Crest.telemetry)
                            .foregroundStyle(Color.CrestAccent.soft)
                            .monospacedDigit()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.CrestText.tertiary)
                    }

                    CrestProgressBar(
                        progress: proximityProgress,
                        height: 5,
                        fillOverride: CrestGradient.fire
                    )
                }
            }
        }
        .buttonStyle(CrestPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("City Rank #\(nudge.currentRank), \(nudge.cpNeededToOvertake) CP to overtake @\(nudge.targetRivalUsername). Tap to view leaderboards.")
    }
}

// MARK: - 4. Grouped Daily Disciplines
private struct HomeHabitsSection: View {
    let habits: [DailyHabitProgress]

    private var completedCount: Int {
        habits.filter { $0.isCompleted }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: CrestSpacing.sm) {
            CrestSectionHeader(
                "Daily Disciplines",
                trailingText: "\(completedCount)/\(habits.count) COMPLETE",
                trailingColor: (completedCount == habits.count && !habits.isEmpty)
                    ? Color.CrestSemantic.success
                    : Color.CrestAccent.soft
            )

            CrestGroupedSurface(cornerRadius: CrestRadius.lg) {
                if habits.isEmpty {
                    Text("Pull down to sync your selected daily habits.")
                        .font(Font.Crest.bodySmall)
                        .foregroundStyle(Color.CrestText.secondary)
                        .padding(CrestSpacing.lg)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    ForEach(Array(habits.enumerated()), id: \.element.id) { index, habit in
                        if index > 0 {
                            Divider()
                                .background(Color.CrestBorder.subtle)
                                .padding(.leading, CrestSpacing.lg)
                        }
                        HomeHabitRow(habit: habit)
                    }
                }
            }
        }
    }
}

private struct HomeHabitRow: View {
    let habit: DailyHabitProgress

    private var statusColor: Color {
        if habit.isCompleted { return Color.CrestSemantic.success }
        if habit.currentQuantity > 0 { return Color.CrestAccent.primary }
        return Color.CrestText.tertiary
    }

    private var cpTextColor: Color {
        if habit.isCompleted { return Color.CrestSemantic.success }
        if habit.cpEarnedToday > 0 { return Color.CrestAccent.soft }
        return Color.CrestText.tertiary
    }

    var body: some View {
        VStack(spacing: CrestSpacing.sm) {
            HStack(spacing: CrestSpacing.sm) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 6, height: 6)

                Image(systemName: habit.iconName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(habit.isCompleted ? Color.CrestSemantic.success : Color.CrestText.secondary)
                    .frame(width: 20)

                Text(habit.displayName)
                    .font(Font.Crest.headline)
                    .foregroundStyle(Color.CrestText.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Spacer()

                HStack(alignment: .firstTextBaseline, spacing: CrestSpacing.sm) {
                    Text("\(habit.formattedCurrentQuantity) / \(habit.formattedTargetQuantity)")
                        .font(Font.Crest.caption)
                        .foregroundStyle(Color.CrestText.secondary)
                        .monospacedDigit()

                    Text("+\(habit.cpEarnedToday)")
                        .font(Font.Crest.cpInline)
                        .foregroundStyle(cpTextColor)
                        .frame(minWidth: 36, alignment: .trailing)
                }
            }

            CrestProgressBar(
                progress: habit.progress,
                height: 3,
                isCompleted: habit.isCompleted
            )
        }
        .padding(.horizontal, CrestSpacing.lg)
        .padding(.vertical, 13)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(habit.displayName): \(habit.formattedCurrentQuantity) of \(habit.formattedTargetQuantity), earned \(habit.cpEarnedToday) CP.")
    }
}

// MARK: - 5. Active Challenge Strip
private struct HomeChallengeBanner: View {
    let challenge: Challenge
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            CrestCard(padding: CrestSpacing.md) {
                VStack(spacing: CrestSpacing.sm) {
                    HStack(spacing: CrestSpacing.md) {
                        Image(systemName: challenge.habitIconName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.CrestAccent.soft)
                            .frame(width: 24)

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text("ACTIVE QUEST")
                                    .font(Font.Crest.telemetry)
                                    .foregroundStyle(Color.CrestAccent.soft)

                                Text("+\(challenge.rewardCP) CP")
                                    .font(Font.Crest.telemetry)
                                    .foregroundStyle(Color.CrestText.secondary)
                            }

                            Text(challenge.title)
                                .font(Font.Crest.headline)
                                .foregroundStyle(Color.CrestText.primary)
                                .lineLimit(1)
                        }

                        Spacer()

                        Text("\(Int(challenge.progressRatio * 100))%")
                            .font(Font.Crest.telemetry)
                            .foregroundStyle(challenge.isCompleted ? Color.CrestSemantic.success : Color.CrestText.secondary)

                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.CrestText.tertiary)
                    }

                    CrestProgressBar(
                        progress: challenge.progressRatio,
                        height: 3,
                        isCompleted: challenge.isCompleted
                    )
                }
            }
        }
        .buttonStyle(CrestPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Active challenge: \(challenge.title), \(challenge.rewardCP) CP reward. Tap to view.")
    }
}
