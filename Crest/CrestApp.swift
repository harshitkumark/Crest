//
//  CrestApp.swift
//  Crest
//
//  Main application entry point.
//

import SwiftUI
import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        NotificationManager.shared.handleDeviceToken(deviceToken)
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        #if DEBUG
        print("[AppDelegate] Failed to register for remote notifications: \(error.localizedDescription)")
        #endif
    }
}

@main
struct CrestApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var appState: AppState
    private let container: AppContainer

    init() {
        #if DEBUG
        if let route = DebugScreenshotRoute.current {
            let mockContainer = AppContainer.mock
            let state = AppState(container: mockContainer)
            state.debugScreenshotRoute = route
            NetworkMonitor.shared.setSimulatedConnected(true)

            switch route {
            case .welcome:
                (mockContainer.authService as? MockAuthService)?.isAuthenticated = false
                state.sessionStatus = .unauthenticated
            case .onboardingArena:
                let tempProfile = Profile(
                    id: UUID(),
                    username: "user_104920",
                    displayName: nil,
                    avatarPreset: "default",
                    cityId: nil
                )
                (mockContainer.authService as? MockAuthService)?.isAuthenticated = true
                (mockContainer.authService as? MockAuthService)?.mockProfile = tempProfile
                state.activeProfile = tempProfile
                state.sessionStatus = .needsOnboarding(userId: tempProfile.id)
            case .home, .log, .compete, .challenges, .friends, .profile, .settings, .notifications:
                let profile = (mockContainer.profileService as? MockProfileService)?.currentProfile
                (mockContainer.authService as? MockAuthService)?.isAuthenticated = true
                (mockContainer.authService as? MockAuthService)?.mockProfile = profile
                if let profile {
                    state.activeProfile = profile
                    state.sessionStatus = .authenticated(profile)
                }
                switch route {
                case .home:
                    state.selectedTab = .home
                case .log:
                    state.selectedTab = .log
                case .compete, .friends:
                    state.selectedTab = .compete
                case .challenges:
                    state.selectedTab = .challenges
                case .profile, .settings, .notifications:
                    state.selectedTab = .profile
                default:
                    break
                }
                if route == .notifications {
                    NotificationManager.shared.debugForceAuthorized = true
                    NotificationManager.shared.authorizationStatus = .authorized
                }
            }

            self.container = mockContainer
            self._appState = StateObject(wrappedValue: state)
            NotificationManager.shared.configure(service: mockContainer.notificationService, appState: state)
            return
        }
        #endif

        let container = AppContainer.live
        let state = AppState(container: container)
        self.container = container
        self._appState = StateObject(wrappedValue: state)
        NotificationManager.shared.configure(service: container.notificationService, appState: state)

        #if DEBUG
        Task {
            await AppTestRunner.runAllSuites()
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
                .environmentObject(appState)
                .preferredColorScheme(.dark)
        }
    }
}
