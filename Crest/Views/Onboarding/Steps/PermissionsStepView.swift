//
//  PermissionsStepView.swift
//  Crest
//
//  Step 5: Permissions primer for Apple HealthKit and Push Notifications.
//  Preserves AGENTS.md Rule 17 privacy commitment.
//

import SwiftUI

public struct PermissionsStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    public init(viewModel: OnboardingViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LayoutTokens.spacingL) {
                VStack(alignment: .leading, spacing: LayoutTokens.spacingS) {
                    Text("Connect sensors")
                        .font(Font.Crest.titleLarge)
                        .foregroundStyle(Color.CrestText.primary)

                    Text("Crest is an authentic competition powered by verified device telemetry. Connect your data sources to start scoring CP.")
                        .font(Font.Crest.bodySmall)
                        .foregroundStyle(Color.CrestText.secondary)
                }
                .accessibilityElement(children: .combine)

                // Apple HealthCard
                CrestCard(
                    glowColor: viewModel.healthKitRequested ? Color.CrestSemantic.success : nil,
                    padding: CrestSpacing.lg,
                    isElevated: true
                ) {
                    VStack(alignment: .leading, spacing: CrestSpacing.md) {
                        HStack(spacing: CrestSpacing.md) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(Color.CrestAccent.soft)
                                .frame(width: 28)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Apple Health")
                                    .font(Font.Crest.headline)
                                    .foregroundStyle(Color.CrestText.primary)

                                Text("Automated Activity Sync")
                                    .font(Font.Crest.caption)
                                    .foregroundStyle(Color.CrestText.secondary)
                            }

                            Spacer()

                            if viewModel.healthKitRequested {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 20))
                                    .foregroundStyle(Color.CrestSemantic.success)
                            }
                        }

                        Text("Syncs steps, workouts, and distance directly. Your private health metrics remain on your device and are never sold or shared with third parties.")
                            .font(Font.Crest.bodySmall)
                            .foregroundStyle(Color.CrestText.secondary)

                        Button {
                            Task {
                                await viewModel.requestHealthKitPermission()
                            }
                        } label: {
                            HStack {
                                Text(viewModel.healthKitRequested ? "HealthKit Connected" : "Connect Apple Health")
                                    .font(Font.Crest.caption.weight(.semibold))
                                Spacer()
                                Image(systemName: viewModel.healthKitRequested ? "checkmark" : "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .padding(.horizontal, CrestSpacing.md)
                            .padding(.vertical, 10)
                            .background(viewModel.healthKitRequested ? Color.CrestSemantic.success.opacity(0.14) : Color.CrestBackground.tertiary)
                            .foregroundStyle(viewModel.healthKitRequested ? Color.CrestSemantic.success : Color.CrestText.primary)
                            .clipShape(RoundedRectangle(cornerRadius: CrestRadius.sm, style: .continuous))
                        }
                        .buttonStyle(CrestPressableButtonStyle())
                    }
                }

                // Competition Alerts Card
                CrestCard(
                    glowColor: viewModel.notificationsRequested ? Color.CrestAccent.primary : nil,
                    padding: CrestSpacing.lg
                ) {
                    VStack(alignment: .leading, spacing: CrestSpacing.md) {
                        HStack(spacing: CrestSpacing.md) {
                            Image(systemName: "bell.badge.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(Color.CrestAccent.soft)
                                .frame(width: 28)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Competition Alerts")
                                    .font(Font.Crest.headline)
                                    .foregroundStyle(Color.CrestText.primary)

                                Text("Overtake & Streak Warnings")
                                    .font(Font.Crest.caption)
                                    .foregroundStyle(Color.CrestText.secondary)
                            }

                            Spacer()

                            if viewModel.notificationsRequested {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 20))
                                    .foregroundStyle(Color.CrestSemantic.success)
                            }
                        }

                        Text("Receive alerts when a rival passes your city rank, or when your daily streak is about to expire.")
                            .font(Font.Crest.bodySmall)
                            .foregroundStyle(Color.CrestText.secondary)

                        Button {
                            Task {
                                await viewModel.requestNotificationPermission()
                            }
                        } label: {
                            HStack {
                                Text(viewModel.notificationsRequested ? "Alerts Enabled" : "Enable Competition Alerts")
                                    .font(Font.Crest.caption.weight(.semibold))
                                Spacer()
                                Image(systemName: viewModel.notificationsRequested ? "checkmark" : "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .padding(.horizontal, CrestSpacing.md)
                            .padding(.vertical, 10)
                            .background(viewModel.notificationsRequested ? Color.CrestAccent.primaryMuted : Color.CrestBackground.tertiary)
                            .foregroundStyle(viewModel.notificationsRequested ? Color.CrestAccent.soft : Color.CrestText.primary)
                            .clipShape(RoundedRectangle(cornerRadius: CrestRadius.sm, style: .continuous))
                        }
                        .buttonStyle(CrestPressableButtonStyle())
                    }
                }

                Spacer(minLength: 32)

                PrimaryButton(
                    title: "Next: Review Profile",
                    icon: "arrow.right"
                ) {
                    viewModel.nextStep()
                }
            }
            .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
            .padding(.top, LayoutTokens.spacingM)
            .padding(.bottom, LayoutTokens.spacingXXL)
        }
    }
}
