//
//  SecondaryButton.swift
//  Crest
//
//  Architectural secondary button matching the matte charcoal & bone ink system.
//

import SwiftUI

public struct SecondaryButton: View {
    public let title: String
    public let icon: String?
    public let isEnabled: Bool
    public let action: () -> Void

    public init(
        _ title: String,
        icon: String? = nil,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.isEnabled = isEnabled
        self.action = action
    }

    public var body: some View {
        Button(action: {
            guard isEnabled else { return }
            HapticManager.shared.buttonTap()
            action()
        }) {
            HStack(spacing: CrestSpacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(title)
                    .font(Font.Crest.headline)
            }
            .foregroundStyle(isEnabled ? Color.CrestText.primary : Color.CrestAccent.disabledText)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 50)
            .background(Color.CrestBackground.tertiary)
            .clipShape(RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: CrestRadius.lg, style: .continuous)
                    .strokeBorder(CrestGradient.specularBorder, lineWidth: 1)
            )
            .opacity(isEnabled ? 1.0 : 0.5)
        }
        .disabled(!isEnabled)
        .buttonStyle(CrestPressableButtonStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    VStack(spacing: 14) {
        SecondaryButton("Leave Challenge", icon: "xmark") {}
        SecondaryButton("Disabled", isEnabled: false) {}
    }
    .padding()
    .background(Color.CrestBackground.primary)
    .preferredColorScheme(.dark)
}
