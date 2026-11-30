//
//  ChallengesView.swift
//  Crest
//
//  Challenges Tab: Daily, Weekly & Community Quests with Thermal Effort hierarchy,
//  crisp vector progress bars, and interactive detail sheet.
//

import SwiftUI

public struct ChallengesView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel: ChallengesViewModel

    public init(container: AppContainerProtocol = AppContainer.mock) {
        _viewModel = StateObject(wrappedValue: ChallengesViewModel(container: container))
    }

    public var body: some View {
        NavigationStack {
            ZStack {
                Color.CrestBackground.primary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: CrestSpacing.lg) {
                        // 1. Editorial Header
                        HStack(alignment: .lastTextBaseline) {
                            Text("Challenges")
                                .font(Font.Crest.titleLarge)
                                .foregroundStyle(Color.CrestText.primary)

                            Spacer()

                            Text("+\(viewModel.potentialRewardCP) CP POOL")
                                .font(Font.Crest.telemetry)
                                .foregroundStyle(Color.CrestAccent.soft)
                        }
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        .padding(.top, CrestSpacing.sm)

                        // 2. Compact Summary Strip
                        ChallengesSummaryStrip(
                            joinedCount: viewModel.joinedChallengesCount,
                            potentialCP: viewModel.potentialRewardCP
                        )
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 3. Underlined Category Filter
                        ChallengeCategoryUnderlineBar(
                            selectedCategory: viewModel.selectedCategory,
                            onSelect: { viewModel.setCategory($0) }
                        )
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 4. Challenge List
                        if viewModel.isLoading && viewModel.challenges.isEmpty {
                            ProgressView()
                                .tint(Color.CrestAccent.primary)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 48)
                        } else if let error = viewModel.errorMessage, viewModel.challenges.isEmpty {
                            VStack(spacing: CrestSpacing.md) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.system(size: 32))
                                    .foregroundStyle(Color.CrestSemantic.error)
                                Text(error)
                                    .font(Font.Crest.body)
                                    .foregroundStyle(Color.CrestText.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 48)
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        } else if viewModel.filteredChallenges.isEmpty {
                            EmptyChallengesView(category: viewModel.selectedCategory)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 48)
                                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        } else {
                            VStack(spacing: CrestSpacing.md) {
                                ForEach(viewModel.filteredChallenges) { challenge in
                                    ChallengeCard(challenge: challenge) {
                                        viewModel.selectChallenge(challenge)
                                    }
                                    .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                                }
                            }
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(.bottom, CrestSpacing.xl)
                }
                .refreshable {
                    await viewModel.fetchChallenges()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .task {
                await viewModel.fetchChallenges()
            }
            .sheet(item: $viewModel.selectedChallenge) { challenge in
                ChallengeDetailSheet(
                    challenge: challenge,
                    standings: viewModel.standings,
                    isLoading: viewModel.isActionLoading,
                    onToggleJoin: {
                        Task {
                            await viewModel.toggleJoin(for: challenge)
                        }
                    },
                    onClose: {
                        viewModel.dismissDetail()
                    }
                )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
        }
    }
}

// MARK: - Summary Strip
private struct ChallengesSummaryStrip: View {
    let joinedCount: Int
    let potentialCP: Int

    var body: some View {
        CrestCard(padding: CrestSpacing.lg, isElevated: true) {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("ACTIVE QUESTS")
                        .font(Font.Crest.telemetry)
                        .foregroundStyle(Color.CrestText.secondary)

                    Text("\(joinedCount) Joined")
                        .font(Font.Crest.athleticMetric)
                        .foregroundStyle(Color.CrestText.primary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Rectangle()
                    .fill(Color.CrestBorder.subtle)
                    .frame(width: 1, height: 34)
                    .padding(.horizontal, CrestSpacing.md)

                VStack(alignment: .leading, spacing: 3) {
                    Text("AVAILABLE REWARD")
                        .font(Font.Crest.telemetry)
                        .foregroundStyle(Color.CrestText.secondary)

                    Text("+\(potentialCP.formatted()) CP")
                        .font(Font.Crest.athleticMetric)
                        .foregroundStyle(Color.CrestAccent.soft)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(joinedCount) active challenges joined. \(potentialCP) CP available to earn.")
    }
}

// MARK: - Underlined Category Strip
private struct ChallengeCategoryUnderlineBar: View {
    let selectedCategory: ChallengeCategoryFilter
    let onSelect: (ChallengeCategoryFilter) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: CrestSpacing.xl) {
                    ForEach(ChallengeCategoryFilter.allCases) { category in
                        let isSelected = (category == selectedCategory)

                        Button {
                            onSelect(category)
                        } label: {
                            VStack(spacing: 8) {
                                Text(category.title)
                                    .font(Font.Crest.bodySmall.weight(.semibold))
                                    .foregroundStyle(isSelected ? Color.CrestAccent.soft : Color.CrestText.secondary)

                                Rectangle()
                                    .fill(isSelected ? Color.CrestAccent.primary : Color.clear)
                                    .frame(height: 2)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(category.title) category")
                        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                    }
                }
            }
            Divider().background(Color.CrestBorder.subtle)
        }
    }
}

// MARK: - Challenge Card
private struct ChallengeCard: View {
    let challenge: Challenge
    let onTap: () -> Void

    private var statusColor: Color {
        if challenge.isCompleted { return Color.CrestSemantic.success }
        if challenge.isJoined { return Color.CrestAccent.soft }
        return Color.CrestText.tertiary
    }

    var body: some View {
        Button(action: onTap) {
            CrestCard(
                glowColor: challenge.isCompleted ? Color.CrestSemantic.success : (challenge.isJoined ? Color.CrestAccent.primary : nil),
                padding: CrestSpacing.lg,
                isElevated: !challenge.isCompleted
            ) {
                VStack(alignment: .leading, spacing: CrestSpacing.md) {
                    HStack(alignment: .top, spacing: CrestSpacing.md) {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Image(systemName: challenge.habitIconName)
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(challenge.isCompleted ? Color.CrestSemantic.success : Color.CrestAccent.soft)

                                Text(challenge.type.uppercased())
                                    .font(Font.Crest.telemetry)
                                    .foregroundStyle(challenge.isCompleted ? Color.CrestSemantic.success : Color.CrestAccent.soft)

                                Text("• \(challenge.timeRemainingText)")
                                    .font(Font.Crest.captionSmall)
                                    .foregroundStyle(Color.CrestText.tertiary)
                            }

                            Text(challenge.title)
                                .font(Font.Crest.headline)
                                .foregroundStyle(Color.CrestText.primary)

                            if let desc = challenge.description {
                                Text(desc)
                                    .font(Font.Crest.caption)
                                    .foregroundStyle(Color.CrestText.secondary)
                                    .lineLimit(2)
                                    .padding(.top, 2)
                            }
                        }

                        Spacer(minLength: CrestSpacing.sm)

                        Text("+\(challenge.rewardCP) CP")
                            .font(Font.Crest.telemetry)
                            .monospacedDigit()
                            .foregroundStyle(challenge.isCompleted ? Color.CrestSemantic.success : Color.CrestAccent.soft)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(
                                (challenge.isCompleted ? Color.CrestSemantic.success : Color.CrestAccent.primary)
                                    .opacity(0.14)
                            )
                            .clipShape(Capsule())
                    }

                    VStack(spacing: 6) {
                        HStack {
                            Text(challenge.isCompleted ? "GOAL HIT" : (challenge.isJoined ? "IN PROGRESS" : "AVAILABLE"))
                                .font(Font.Crest.telemetry)
                                .foregroundStyle(statusColor)

                            Spacer()

                            Text("\(challenge.formattedCurrent) / \(challenge.formattedTarget)")
                                .font(Font.Crest.telemetry)
                                .monospacedDigit()
                                .foregroundStyle(Color.CrestText.primary)
                        }

                        CrestProgressBar(
                            progress: challenge.progressRatio,
                            height: 5,
                            isCompleted: challenge.isCompleted
                        )
                    }
                }
            }
        }
        .buttonStyle(CrestPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(challenge.title), \(challenge.type), \(Int(challenge.progressRatio * 100)) percent complete, reward \(challenge.rewardCP) CP, \(challenge.timeRemainingText)")
    }
}

// MARK: - Challenge Detail Sheet
private struct ChallengeDetailSheet: View {
    let challenge: Challenge
    let standings: [LeaderboardEntry]
    let isLoading: Bool
    let onToggleJoin: () -> Void
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CrestSpacing.lg) {
                    ZStack {
                        Circle()
                            .fill(Color.CrestAccent.primaryMuted)
                            .frame(width: 76, height: 76)

                        Image(systemName: challenge.habitIconName)
                            .font(.system(size: 30, weight: .semibold))
                            .foregroundStyle(Color.CrestAccent.soft)
                    }
                    .overlay(
                        Circle()
                            .strokeBorder(Color.CrestAccent.primary.opacity(0.45), lineWidth: 1.5)
                    )
                    .padding(.top, CrestSpacing.md)

                    VStack(spacing: 6) {
                        Text(challenge.type.uppercased())
                            .font(Font.Crest.telemetry)
                            .foregroundStyle(Color.CrestAccent.soft)

                        Text(challenge.title)
                            .font(Font.Crest.titleSmall)
                            .foregroundStyle(Color.CrestText.primary)
                            .multilineTextAlignment(.center)

                        if let desc = challenge.description {
                            Text(desc)
                                .font(Font.Crest.bodySmall)
                                .foregroundStyle(Color.CrestText.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        }
                    }

                    HStack(spacing: CrestSpacing.md) {
                        StatTile(
                            icon: "target",
                            value: challenge.formattedTarget,
                            label: "Goal",
                            valueColor: Color.CrestAccent.soft
                        )

                        StatTile(
                            icon: "trophy.fill",
                            value: "+\(challenge.rewardCP)",
                            label: "Reward CP",
                            valueColor: Color.CrestRank.gold
                        )

                        StatTile(
                            icon: "clock.fill",
                            value: challenge.timeRemainingText,
                            label: "Remaining",
                            valueColor: Color.CrestText.primary
                        )
                    }
                    .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                    VStack(alignment: .leading, spacing: CrestSpacing.sm) {
                        HStack {
                            Text("YOUR PROGRESS")
                                .font(Font.Crest.telemetry)
                                .foregroundStyle(Color.CrestText.secondary)
                            Spacer()
                            Text("\(challenge.formattedCurrent) / \(challenge.formattedTarget)")
                                .font(Font.Crest.telemetry)
                                .monospacedDigit()
                                .foregroundStyle(challenge.isCompleted ? Color.CrestSemantic.success : Color.CrestAccent.soft)
                        }

                        CrestProgressBar(
                            progress: challenge.progressRatio,
                            height: 6,
                            isCompleted: challenge.isCompleted
                        )
                    }
                    .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                    if !standings.isEmpty {
                        VStack(alignment: .leading, spacing: CrestSpacing.sm) {
                            CrestSectionHeader("Top Participants")

                            CrestGroupedSurface {
                                ForEach(Array(standings.enumerated()), id: \.element.id) { index, athlete in
                                    if index > 0 {
                                        Divider().background(Color.CrestBorder.subtle)
                                    }
                                    HStack(spacing: CrestSpacing.md) {
                                        Text("#\(athlete.rank)")
                                            .font(Font.Crest.rankNumber)
                                            .foregroundStyle(athlete.rankColor)
                                            .frame(width: 30, alignment: .leading)

                                        Image(systemName: athlete.avatarIconName)
                                            .font(.system(size: 14))
                                            .foregroundStyle(Color.CrestAccent.soft)

                                        Text(athlete.displayName ?? athlete.username)
                                            .font(Font.Crest.bodySmall.weight(.semibold))
                                            .foregroundStyle(Color.CrestText.primary)

                                        Spacer()

                                        Text("\(athlete.totalCP.formatted()) CP")
                                            .font(Font.Crest.telemetry)
                                            .monospacedDigit()
                                            .foregroundStyle(Color.CrestText.secondary)
                                    }
                                    .padding(.horizontal, CrestSpacing.lg)
                                    .padding(.vertical, 12)
                                }
                            }
                        }
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                    }

                    Spacer(minLength: 16)

                    if challenge.isJoined {
                        SecondaryButton(
                            "Leave Challenge",
                            icon: "xmark",
                            action: onToggleJoin
                        )
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                    } else {
                        PrimaryButton(
                            "Join Challenge",
                            icon: "plus",
                            isLoading: isLoading,
                            action: onToggleJoin
                        )
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                    }
                }
                .padding(.bottom, CrestSpacing.lg)
            }
            .background(Color.CrestBackground.primary.ignoresSafeArea())
            .navigationTitle("Challenge Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", action: onClose)
                        .foregroundStyle(Color.CrestAccent.soft)
                }
            }
        }
    }
}

private struct EmptyChallengesView: View {
    let category: ChallengeCategoryFilter

    var body: some View {
        VStack(spacing: CrestSpacing.md) {
            Image(systemName: "flag.slash")
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(Color.CrestText.tertiary)

            Text("No \(category.title) Challenges")
                .font(Font.Crest.headline)
                .foregroundStyle(Color.CrestText.primary)

            Text("Check back soon for new daily and weekly discipline quests.")
                .font(Font.Crest.bodySmall)
                .foregroundStyle(Color.CrestText.secondary)
                .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    ChallengesView()
        .environmentObject(AppState())
        .preferredColorScheme(.dark)
}
