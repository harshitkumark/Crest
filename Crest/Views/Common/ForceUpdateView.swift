//
//  ForceUpdateView.swift
//  Crest
//
//  Blocking modal view displayed when current build is below minimum supported version.
//

import SwiftUI

public struct ForceUpdateView: View {
    public let versionInfo: AppVersionInfo
    public var onDismiss: (() -> Void)?

    public init(
        versionInfo: AppVersionInfo = AppVersionInfo(),
        onDismiss: (() -> Void)? = nil
    ) {
        self.versionInfo = versionInfo
        self.onDismiss = onDismiss
    }

    public var body: some View {
        ZStack(alignment: .top) {
            Color.CrestBackground.primary.ignoresSafeArea()
            CrestTopographicBackdrop(accentOpacity: 0.06)
                .ignoresSafeArea()

            VStack(spacing: CrestSpacing.lg) {
                Spacer()

                CrestBrandMark(size: 36)

                VStack(spacing: 8) {
                    Text("UPDATE REQUIRED")
                        .font(Font.Crest.telemetry)
                        .foregroundStyle(Color.CrestAccent.soft)
                        .tracking(1.6)

                    Text("Upgrade to Keep Competing")
                        .font(Font.Crest.titleLarge)
                        .foregroundStyle(Color.CrestText.primary)
                        .multilineTextAlignment(.center)

                    Text("A newer version of Crest is required to continue syncing activities, calculating CP, and competing on leaderboards.")
                        .font(Font.Crest.bodySmall)
                        .foregroundStyle(Color.CrestText.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                }

                if let notes = versionInfo.releaseNotes {
                    CrestCard(padding: CrestSpacing.lg) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("WHAT'S NEW IN v\(versionInfo.minSupportedVersion)")
                                .font(Font.Crest.telemetry)
                                .foregroundStyle(Color.CrestAccent.soft)

                            Text(notes)
                                .font(Font.Crest.caption)
                                .foregroundStyle(Color.CrestText.secondary)
                                .lineSpacing(3)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                }

                Spacer()

                VStack(spacing: CrestSpacing.md) {
                    PrimaryButton("Update via App Store", icon: "arrow.down.app.fill") {
                        UIApplication.shared.open(versionInfo.appStoreURL)
                    }

                    #if DEBUG
                    if let onDismiss {
                        Button("Developer Mode: Dismiss Screen", action: onDismiss)
                            .font(Font.Crest.caption)
                            .foregroundStyle(Color.CrestText.tertiary)
                    }
                    #endif
                }
                .padding(.horizontal, LayoutTokens.screenHorizontalPadding)
                .padding(.bottom, CrestSpacing.lg)
            }
        }
    }
}

#Preview {
    ForceUpdateView()
        .preferredColorScheme(.dark)
}
