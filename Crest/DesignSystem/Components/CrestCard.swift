//
//  CrestCard.swift
//  Crest
//
//  Architectural dark-grey surface container with top-lit specular edge.
//

import SwiftUI

public struct CrestCard<Content: View>: View {
    public let cornerRadius: CGFloat
    public let isHighlighted: Bool
    public let accentColor: Color
    public let padding: CGFloat
    public let isElevated: Bool
    public let content: Content

    public init(
        cornerRadius: CGFloat = CrestRadius.lg,
        isHighlighted: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.isHighlighted = isHighlighted
        self.accentColor = Color.CrestAccent.primary
        self.padding = CrestSpacing.lg
        self.isElevated = false
        self.content = content()
    }

    public init(
        glowColor: Color? = nil,
        cornerRadius: CGFloat = CrestRadius.lg,
        padding: CGFloat = CrestSpacing.lg,
        isHighlighted: Bool = false,
        isElevated: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.isElevated = isElevated
        if let glowColor {
            self.accentColor = glowColor
            self.isHighlighted = true
        } else {
            self.accentColor = Color.CrestAccent.primary
            self.isHighlighted = isHighlighted
        }
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .crestCardStyle(
                cornerRadius: cornerRadius,
                isHighlighted: isHighlighted,
                accentColor: accentColor,
                isElevated: isElevated
            )
    }
}

#Preview {
    VStack(spacing: 16) {
        CrestCard {
            VStack(alignment: .leading, spacing: 6) {
                Text("Daily Goal")
                    .font(Font.Crest.caption)
                    .foregroundStyle(Color.CrestText.secondary)
                Text("10,000 steps")
                    .font(Font.Crest.titleSmall)
                    .foregroundStyle(Color.CrestText.primary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        CrestCard(isHighlighted: true, isElevated: true) {
            Text("Elevated Highlighted Surface")
                .font(Font.Crest.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    .padding()
    .background(Color.CrestBackground.primary)
    .preferredColorScheme(.dark)
}
