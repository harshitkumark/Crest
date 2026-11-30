//
//  CompeteView.swift
//  Crest
//
//  Compete Tab: City, Global & Friends Leaderboards with metallic-rimmed Top 3 stage,
//  grouped challenger table, frosted My Standing dock, and athlete sheet.
//

import SwiftUI

public struct CompeteView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel: CompeteViewModel
    @State private var showFriendsSheet: Bool = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let container: AppContainerProtocol

    public init(container: AppContainerProtocol = AppContainer.mock, initialShowFriendsSheet: Bool = false) {
        self.container = container
        _viewModel = StateObject(wrappedValue: CompeteViewModel(container: container))
        _showFriendsSheet = State(initialValue: initialShowFriendsSheet)
    }

    public var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color.CrestBackground.primary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CrestSpacing.lg) {
                        // 1. Header + Friends Pill
                        HStack(alignment: .center) {
                            Text("Compete")
                                .font(Font.Crest.titleLarge)
                                .foregroundStyle(Color.CrestText.primary)

                            Spacer()

                            Button {
                                showFriendsSheet = true
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "person.2.fill")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(Color.CrestAccent.soft)
                                    Text("Friends")
                                        .font(Font.Crest.caption.weight(.semibold))
                                        .foregroundStyle(Color.CrestText.primary)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .crestCardStyle(cornerRadius: CrestRadius.full, isElevated: true)
                            }
                            .buttonStyle(CrestPressableButtonStyle())
                            .accessibilityLabel("Friends and Social")
                        }
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        .padding(.top, CrestSpacing.sm)

                        // 2. Scope Segmented Control (City / Global / Friends)
                        CrestSegmentedControl(
                            options: LeaderboardScope.allCases,
                            selection: Binding(
                                get: { viewModel.selectedScope },
                                set: { viewModel.setScope($0) }
                            ),
                            title: { $0.title },
                            onSelect: { viewModel.setScope($0) }
                        )
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        // 3. Minimal Underlined Period Filter Strip
                        PeriodUnderlineBar(
                            selectedPeriod: viewModel.selectedPeriod,
                            onSelect: { viewModel.setPeriod($0) }
                        )
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                        if viewModel.isLoading && viewModel.entries.isEmpty {
                            ProgressView()
                                .tint(Color.CrestAccent.primary)
                                .padding(.top, 60)
                        } else if let error = viewModel.errorMessage, viewModel.entries.isEmpty {
                            VStack(spacing: CrestSpacing.md) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.system(size: 32))
                                    .foregroundStyle(Color.CrestSemantic.error)
                                Text(error)
                                    .font(Font.Crest.body)
                                    .foregroundStyle(Color.CrestText.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.top, 60)
                            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                        } else {
                            // 4. Architectural Top 3 Stage
                            if !viewModel.topThree.isEmpty {
                                PodiumStageView(
                                    podium: viewModel.topThree,
                                    onSelect: { viewModel.selectAthlete($0) }
                                )
                                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                            }

                            // 5. Grouped Ranked Leaderboard Table (#4+)
                            if !viewModel.remainingEntries.isEmpty {
                                VStack(alignment: .leading, spacing: CrestSpacing.sm) {
                                    CrestSectionHeader(
                                        "Challengers",
                                        trailingText: "\(viewModel.entries.count) ATHLETES",
                                        trailingColor: Color.CrestText.tertiary
                                    )

                                    CrestGroupedSurface(cornerRadius: CrestRadius.lg) {
                                        ForEach(Array(viewModel.remainingEntries.enumerated()), id: \.element.id) { index, entry in
                                            if index > 0 {
                                                Divider()
                                                    .background(Color.CrestBorder.subtle)
                                                    .padding(.leading, 48)
                                            }
                                            LeaderboardTableRow(entry: entry) {
                                                viewModel.selectAthlete(entry)
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                            }
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(.bottom, CrestSpacing.xl)
                }
                .refreshable {
                    await viewModel.fetchLeaderboard()
                }

                // 6. Sticky Frosted Glass My Standing Dock
                if let my = viewModel.myEntry {
                    PinnedMyRankBar(
                        entry: my,
                        nudgeText: viewModel.overtakeNudgeText,
                        onTap: { viewModel.selectAthlete(my) }
                    )
                    .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                    .padding(.bottom, CrestSpacing.sm)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .task {
                await viewModel.fetchLeaderboard()
            }
            .sheet(item: $viewModel.selectedAthlete) { athlete in
                AthleteProfileSheet(
                    athlete: athlete,
                    onCheer: {
                        Task {
                            try? await container.socialService.cheerFriend(targetUserId: athlete.userId)
                        }
                    },
                    onClose: {
                        viewModel.dismissAthleteProfile()
                    }
                )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showFriendsSheet) {
                FriendsView(container: container)
            }
        }
    }
}

// MARK: - Period Underline Filter
private struct PeriodUnderlineBar: View {
    let selectedPeriod: LeaderboardPeriod
    let onSelect: (LeaderboardPeriod) -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: CrestSpacing.xl) {
                ForEach(LeaderboardPeriod.allCases) { period in
                    let isSelected = (period == selectedPeriod)

                    Button {
                        onSelect(period)
                    } label: {
                        VStack(spacing: 8) {
                            Text(period.title)
                                .font(Font.Crest.bodySmall.weight(.semibold))
                                .foregroundStyle(isSelected ? Color.CrestAccent.soft : Color.CrestText.secondary)

                            Rectangle()
                                .fill(isSelected ? Color.CrestAccent.primary : Color.clear)
                                .frame(height: 2)
                        }
                        .fixedSize(horizontal: true, vertical: false)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(period.title) timeframe")
                    .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                }
                Spacer()
            }

            Divider().background(Color.CrestBorder.subtle)
        }
    }
}

// MARK: - Top 3 Architectural Stage
private struct PodiumStageView: View {
    let podium: [LeaderboardEntry]
    let onSelect: (LeaderboardEntry) -> Void

    private var first: LeaderboardEntry? { podium.first(where: { $0.rank == 1 }) }
    private var second: LeaderboardEntry? { podium.first(where: { $0.rank == 2 }) }
    private var third: LeaderboardEntry? { podium.first(where: { $0.rank == 3 }) }

    var body: some View {
        HStack(alignment: .bottom, spacing: CrestSpacing.sm) {
            if let entry = second {
                PodiumSlotCard(
                    entry: entry,
                    accentColor: Color.CrestRank.silver,
                    avatarSize: 46,
                    isFirst: false,
                    onTap: { onSelect(entry) }
                )
            }

            if let entry = first {
                PodiumSlotCard(
                    entry: entry,
                    accentColor: Color.CrestAccent.soft,
                    avatarSize: 54,
                    isFirst: true,
                    onTap: { onSelect(entry) }
                )
            }

            if let entry = third {
                PodiumSlotCard(
                    entry: entry,
                    accentColor: Color.CrestRank.bronze,
                    avatarSize: 44,
                    isFirst: false,
                    onTap: { onSelect(entry) }
                )
            }
        }
    }
}

private struct PodiumSlotCard: View {
    let entry: LeaderboardEntry
    let accentColor: Color
    let avatarSize: CGFloat
    let isFirst: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: CrestSpacing.sm) {
                ZStack(alignment: .bottom) {
                    Circle()
                        .fill(isFirst ? Color.CrestAccent.primaryMuted : Color.CrestBackground.tertiary)
                        .frame(width: avatarSize, height: avatarSize)
                        .overlay(
                            Image(systemName: entry.avatarIconName)
                                .font(.system(size: avatarSize * 0.42, weight: .semibold))
                                .foregroundStyle(accentColor)
                        )
                        .overlay(
                            Circle()
                                .strokeBorder(accentColor.opacity(isFirst ? 0.85 : 0.6), lineWidth: isFirst ? 2 : 1.5)
                        )

                    Text("\(entry.rank)")
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundStyle(Color.CrestText.inverse)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(accentColor)
                        .clipShape(Capsule())
                        .offset(y: 6)
                }
                .padding(.bottom, 6)

                VStack(spacing: 2) {
                    Text(entry.displayName ?? entry.username)
                        .font(Font.Crest.caption.weight(.semibold))
                        .foregroundStyle(Color.CrestText.primary)
                        .lineLimit(1)

                    Text("\(entry.totalCP.formatted()) CP")
                        .font(Font.Crest.telemetry)
                        .monospacedDigit()
                        .foregroundStyle(isFirst ? Color.CrestAccent.soft : Color.CrestText.secondary)
                }

                RankChangeBadge(change: entry.rankChange)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, isFirst ? 16 : 12)
            .frame(maxWidth: .infinity)
            .background(
                Group {
                    if isFirst {
                        LinearGradient(
                            colors: [Color.CrestAccent.primary.opacity(0.14), Color.CrestBackground.secondary],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    } else {
                        Color.CrestBackground.secondary
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous)
                    .strokeBorder(
                        isFirst ? Color.CrestAccent.primary.opacity(0.45) : Color.CrestBorder.default,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(CrestPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Rank \(entry.rank), \(entry.displayName ?? entry.username), \(entry.totalCP) CP")
    }
}

// MARK: - Grouped Leaderboard Row
private struct LeaderboardTableRow: View {
    let entry: LeaderboardEntry
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .leading) {
                HStack(spacing: CrestSpacing.md) {
                    Text(String(format: "%02d", entry.rank))
                        .font(Font.Crest.rankNumber)
                        .monospacedDigit()
                        .foregroundStyle(entry.isCurrentUser ? Color.CrestAccent.soft : Color.CrestText.tertiary)
                        .frame(width: 28, alignment: .leading)

                    ZStack {
                        Circle()
                            .fill(entry.isCurrentUser ? Color.CrestAccent.primaryMuted : Color.CrestBackground.tertiary)
                            .frame(width: 36, height: 36)

                        Image(systemName: entry.avatarIconName)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(entry.isCurrentUser ? Color.CrestAccent.soft : Color.CrestText.secondary)
                    }
                    .overlay(
                        Circle()
                            .strokeBorder(entry.isCurrentUser ? Color.CrestAccent.primary.opacity(0.6) : Color.clear, lineWidth: 1.5)
                    )

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(entry.displayName ?? entry.username)
                                .font(Font.Crest.bodySmall.weight(.semibold))
                                .foregroundStyle(Color.CrestText.primary)
                                .lineLimit(1)

                            if entry.isCurrentUser {
                                Text("YOU")
                                    .font(.system(size: 9, weight: .heavy, design: .monospaced))
                                    .foregroundStyle(Color.CrestText.inverse)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1)
                                    .background(Color.CrestAccent.primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                            }
                        }

                        HStack(spacing: 5) {
                            Text("@\(entry.username)")
                                .font(Font.Crest.captionSmall)
                                .foregroundStyle(Color.CrestText.tertiary)

                            if let city = entry.cityName {
                                Text("• \(city)")
                                    .font(Font.Crest.captionSmall)
                                    .foregroundStyle(Color.CrestText.secondary)
                            }
                        }
                    }

                    Spacer()

                    RankChangeBadge(change: entry.rankChange)

                    Text("\(entry.totalCP.formatted())")
                        .font(Font.Crest.cpInline)
                        .monospacedDigit()
                        .foregroundStyle(entry.isCurrentUser ? Color.CrestAccent.soft : Color.CrestText.primary)
                        .frame(minWidth: 48, alignment: .trailing)
                }
                .padding(.horizontal, CrestSpacing.lg)
                .padding(.vertical, 12)

                if entry.isCurrentUser {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.CrestAccent.primary)
                        .frame(width: 3)
                        .padding(.vertical, 8)
                }
            }
            .background(entry.isCurrentUser ? Color.CrestAccent.primaryMuted : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Rank \(entry.rank), \(entry.displayName ?? entry.username), \(entry.totalCP) CP, rank change \(entry.rankChange)")
    }
}

// MARK: - Sticky Frosted Glass Standing Dock
private struct PinnedMyRankBar: View {
    let entry: LeaderboardEntry
    let nudgeText: String?
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: CrestSpacing.md) {
                Text("#\(entry.rank)")
                    .font(Font.Crest.rankNumber)
                    .monospacedDigit()
                    .foregroundStyle(Color.CrestAccent.soft)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.CrestAccent.primaryMuted)
                    .clipShape(RoundedRectangle(cornerRadius: CrestRadius.sm, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(nudgeText ?? (entry.displayName ?? "@\(entry.username)"))
                        .font(Font.Crest.caption.weight(.semibold))
                        .foregroundStyle(Color.CrestText.primary)
                        .lineLimit(1)

                    Text("@\(entry.username)\(entry.cityName.map { " • \($0)" } ?? "")")
                        .font(Font.Crest.captionSmall)
                        .foregroundStyle(Color.CrestText.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 1) {
                    Text("\(entry.totalCP.formatted())")
                        .font(Font.Crest.cpInline)
                        .monospacedDigit()
                        .foregroundStyle(Color.CrestAccent.soft)
                    Text("CP")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.CrestText.tertiary)
                }
            }
            .padding(.horizontal, CrestSpacing.md)
            .padding(.vertical, 11)
            .background(.ultraThinMaterial)
            .background(Color.CrestBackground.elevated.opacity(0.82))
            .clipShape(RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous)
                    .strokeBorder(Color.CrestAccent.primary.opacity(0.45), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.45), radius: 14, y: 6)
        }
        .buttonStyle(CrestPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Your Standing: Rank \(entry.rank), \(entry.totalCP) CP. \(nudgeText ?? "")")
    }
}

// MARK: - Rank Change Indicator
private struct RankChangeBadge: View {
    let change: Int

    var body: some View {
        HStack(spacing: 2) {
            if change > 0 {
                Image(systemName: "arrow.up")
                    .font(.system(size: 9, weight: .bold))
                Text("\(change)")
                    .font(Font.Crest.telemetry)
            } else if change < 0 {
                Image(systemName: "arrow.down")
                    .font(.system(size: 9, weight: .bold))
                Text("\(abs(change))")
                    .font(Font.Crest.telemetry)
            } else {
                Text("—")
                    .font(Font.Crest.telemetry)
            }
        }
        .foregroundStyle(changeColor)
    }

    private var changeColor: Color {
        if change > 0 { return Color.CrestSemantic.success }
        if change < 0 { return Color.CrestSemantic.error }
        return Color.CrestText.tertiary
    }
}

// MARK: - Athlete Public Profile Sheet
private struct AthleteProfileSheet: View {
    let athlete: LeaderboardEntry
    let onCheer: () -> Void
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: CrestSpacing.lg) {
                ZStack {
                    Circle()
                        .fill(Color.CrestBackground.tertiary)
                        .frame(width: 84, height: 84)

                    Image(systemName: athlete.avatarIconName)
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(athlete.rankColor)
                }
                .overlay(
                    Circle()
                        .strokeBorder(athlete.rankColor.opacity(0.75), lineWidth: 2)
                )
                .padding(.top, CrestSpacing.md)

                VStack(spacing: 4) {
                    Text(athlete.displayName ?? athlete.username)
                        .font(Font.Crest.titleSmall)
                        .foregroundStyle(Color.CrestText.primary)

                    Text("@\(athlete.username)")
                        .font(Font.Crest.bodySmall)
                        .foregroundStyle(Color.CrestText.tertiary)

                    if let city = athlete.cityName {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 12))
                            Text(city)
                        }
                        .font(Font.Crest.caption)
                        .foregroundStyle(Color.CrestAccent.soft)
                        .padding(.top, 2)
                    }
                }

                HStack(spacing: CrestSpacing.md) {
                    StatTile(
                        icon: "trophy.fill",
                        value: "#\(athlete.rank)",
                        label: "Rank",
                        valueColor: athlete.rankColor
                    )

                    StatTile(
                        icon: "flame.fill",
                        value: "\(athlete.totalCP.formatted())",
                        label: "Total CP",
                        valueColor: Color.CrestAccent.soft
                    )

                    StatTile(
                        icon: athlete.rankChange >= 0 ? "arrow.up.right" : "arrow.down.right",
                        value: athlete.rankChange >= 0 ? "+\(athlete.rankChange)" : "\(athlete.rankChange)",
                        label: "Trend",
                        valueColor: athlete.rankChange >= 0 ? Color.CrestSemantic.success : Color.CrestSemantic.error
                    )
                }
                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                VStack(alignment: .leading, spacing: CrestSpacing.sm) {
                    CrestSectionHeader("Showcased Badges")
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)

                    HStack(spacing: CrestSpacing.md) {
                        BadgeIcon(icon: "flame.fill", title: "7d Streak", color: Color.CrestAccent.primary)
                        BadgeIcon(icon: "bolt.fill", title: "Century Run", color: Color.CrestAccent.soft)
                        BadgeIcon(icon: "crown.fill", title: "Top 10", color: Color.CrestRank.gold)
                    }
                    .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                }

                Spacer()

                PrimaryButton(
                    athlete.isCurrentUser ? "Done" : "Cheer Athlete",
                    icon: athlete.isCurrentUser ? "checkmark" : "hands.clap.fill",
                    tone: .bone,
                    action: {
                        if !athlete.isCurrentUser {
                            onCheer()
                        }
                        HapticManager.celebration()
                        onClose()
                    }
                )
                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                .padding(.bottom, CrestSpacing.md)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.CrestBackground.primary.ignoresSafeArea())
            .navigationTitle("Athlete Profile")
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

private struct BadgeIcon: View {
    let icon: String
    let title: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous)
                    .fill(Color.CrestBackground.secondary)
                    .frame(width: 52, height: 52)

                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(color)
            }
            .overlay(
                RoundedRectangle(cornerRadius: CrestRadius.md, style: .continuous)
                    .strokeBorder(color.opacity(0.3), lineWidth: 1)
            )

            Text(title)
                .font(Font.Crest.captionSmall.weight(.medium))
                .foregroundStyle(Color.CrestText.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    CompeteView()
        .environmentObject(AppState())
        .preferredColorScheme(.dark)
}
