//
//  RootView.swift
//  Crest
//
//  Root view switching between loading, auth, onboarding, and main app.
//

import SwiftUI

public struct RootView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var networkMonitor = NetworkMonitor.shared
    @State private var versionInfo = AppVersionInfo()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let container: AppContainerProtocol

    public init(container: AppContainerProtocol = AppContainer.mock) {
        self.container = container
    }

    public var body: some View {
        ZStack(alignment: .top) {
            if versionInfo.isUpdateRequired {
                ForceUpdateView(versionInfo: versionInfo) {
                    versionInfo.forceUpdateEnabled = false
                }
            } else {
                Group {
                    switch appState.sessionStatus {
                    case .loading:
                        LoadingView()
                    case .unauthenticated:
                        WelcomeView(container: container)
                    case .needsOnboarding:
                        #if DEBUG
                        OnboardingContainerView(
                            container: container,
                            initialStep: appState.debugScreenshotRoute == .onboardingArena ? .city : .username
                        )
                        #else
                        OnboardingContainerView(container: container)
                        #endif
                    case .authenticated:
                        MainTabView(container: container)
                    }
                }

                // Global Offline Notification Banner
                if !networkMonitor.isConnected {
                    OfflineBannerView()
                        .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                        .zIndex(999)
                }
            }
        }
        .environmentObject(networkMonitor)
        .animation(reduceMotion ? nil : MotionTokens.springStandard, value: networkMonitor.isConnected)
        .task {
            await appState.checkCurrentSession()
        }
    }
}

private struct LoadingView: View {
    var body: some View {
        ZStack {
            Color.CrestBackground.primary.ignoresSafeArea()

            VStack {
                CrestTopographicBackdrop(accentOpacity: 0.05)
                Spacer()
            }
            .ignoresSafeArea()

            VStack(spacing: CrestSpacing.md) {
                CrestBrandMark(size: 30)

                Text("CREST")
                    .font(Font.Crest.telemetry)
                    .tracking(4)
                    .foregroundStyle(Color.CrestText.primary)

                ProgressView()
                    .tint(Color.CrestAccent.primary)
                    .padding(.top, CrestSpacing.xs)
            }
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AppState())
        .preferredColorScheme(.dark)
}
