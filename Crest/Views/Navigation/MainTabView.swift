//
//  MainTabView.swift
//  Crest
//
//  5-tab navigation bar (Home, Log, Compete, Challenges, Profile)
//  matching Deep Obsidian & Burnt Ember aesthetic (AGENTS.md Rule 18).
//

import SwiftUI

public struct MainTabView: View {
    @EnvironmentObject private var appState: AppState
    private let container: AppContainerProtocol

    public init(container: AppContainerProtocol = AppContainer.mock) {
        self.container = container
    }

    public var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView(container: container)
                .tabItem {
                    Label(MainTab.home.title, systemImage: MainTab.home.iconName)
                }
                .tag(MainTab.home)

            ManualLogView(container: container)
                .tabItem {
                    Label(MainTab.log.title, systemImage: MainTab.log.iconName)
                }
                .tag(MainTab.log)

            #if DEBUG
            CompeteView(
                container: container,
                initialShowFriendsSheet: appState.debugScreenshotRoute == .friends
            )
            .tabItem {
                Label(MainTab.compete.title, systemImage: MainTab.compete.iconName)
            }
            .tag(MainTab.compete)
            #else
            CompeteView(container: container)
                .tabItem {
                    Label(MainTab.compete.title, systemImage: MainTab.compete.iconName)
                }
                .tag(MainTab.compete)
            #endif

            ChallengesView(container: container)
                .tabItem {
                    Label(MainTab.challenges.title, systemImage: MainTab.challenges.iconName)
                }
                .tag(MainTab.challenges)

            #if DEBUG
            ProfileView(
                container: container,
                initialShowNotifications: appState.debugScreenshotRoute == .notifications,
                initialShowSettings: appState.debugScreenshotRoute == .settings
            )
            .tabItem {
                Label(MainTab.profile.title, systemImage: MainTab.profile.iconName)
            }
            .tag(MainTab.profile)
            #else
            ProfileView(container: container)
                .tabItem {
                    Label(MainTab.profile.title, systemImage: MainTab.profile.iconName)
                }
                .tag(MainTab.profile)
            #endif
        }
        .tint(Color.CrestAccent.primary)
        .background(Color.CrestBackground.primary.ignoresSafeArea())
    }
}

#Preview {
    MainTabView()
        .environmentObject(AppState())
        .preferredColorScheme(.dark)
}
