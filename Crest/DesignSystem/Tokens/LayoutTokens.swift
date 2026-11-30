//
//  LayoutTokens.swift
//  Crest
//
//  Spacing, corner radii, and specular surface modifiers.
//

import SwiftUI

public enum CrestSpacing {
    /// 2pt: Micro gap between icon and text
    public static let xxs: CGFloat = 2

    /// 4pt: Tight inline spacing
    public static let xs: CGFloat = 4

    /// 8pt: Between related elements
    public static let sm: CGFloat = 8

    /// 12pt: Standard component padding
    public static let md: CGFloat = 12

    /// 16pt: Card padding, between sections
    public static let lg: CGFloat = 16

    /// 24pt: Between major sections
    public static let xl: CGFloat = 24

    /// 32pt: Screen-level vertical padding
    public static let xxl: CGFloat = 32

    /// 48pt: Hero breathing room
    public static let xxxl: CGFloat = 48
}

public enum CrestRadius {
    /// 8pt: Small chips, tags, badges
    public static let sm: CGFloat = 8

    /// 12pt: Input fields, segmented tabs
    public static let md: CGFloat = 12

    /// 16pt: Standard surfaces, buttons
    public static let lg: CGFloat = 16

    /// 22pt: Hero cards, console modules, sheets
    public static let xl: CGFloat = 22

    /// 9999pt: Circular elements
    public static let full: CGFloat = 9999
}

// MARK: - Architectural Surface Modifier (Top-lit hairline specular border, zero harsh glare)
public struct CrestCardStyle: ViewModifier {
    public var cornerRadius: CGFloat
    public var isHighlighted: Bool
    public var accentColor: Color
    public var isElevated: Bool

    public init(
        cornerRadius: CGFloat = CrestRadius.lg,
        isHighlighted: Bool = false,
        accentColor: Color = Color.CrestAccent.primary,
        isElevated: Bool = false
    ) {
        self.cornerRadius = cornerRadius
        self.isHighlighted = isHighlighted
        self.accentColor = accentColor
        self.isElevated = isElevated
    }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return content
            .background(
                Group {
                    if isElevated {
                        CrestGradient.card
                    } else {
                        Color.CrestBackground.secondary
                    }
                }
            )
            .clipShape(shape)
            .overlay(
                shape.strokeBorder(
                    isHighlighted
                        ? AnyShapeStyle(
                            LinearGradient(
                                colors: [accentColor.opacity(0.65), accentColor.opacity(0.25)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        : AnyShapeStyle(CrestGradient.specularBorder),
                    lineWidth: isHighlighted ? 1.2 : 1.0
                )
            )
    }
}

public extension View {
    func crestCardStyle(
        cornerRadius: CGFloat = CrestRadius.lg,
        isHighlighted: Bool = false,
        accentColor: Color = Color.CrestAccent.primary,
        isElevated: Bool = false
    ) -> some View {
        self.modifier(
            CrestCardStyle(
                cornerRadius: cornerRadius,
                isHighlighted: isHighlighted,
                accentColor: accentColor,
                isElevated: isElevated
            )
        )
    }
}

// MARK: - Direct Layout Token Aliases
public enum LayoutTokens {
    public static let spacingXS: CGFloat = CrestSpacing.xs
    public static let spacingS: CGFloat = CrestSpacing.sm
    public static let spacingM: CGFloat = CrestSpacing.md
    public static let spacingL: CGFloat = CrestSpacing.lg
    public static let spacingXL: CGFloat = CrestSpacing.xl
    public static let spacingXXL: CGFloat = CrestSpacing.xxl

    public static let paddingS: CGFloat = CrestSpacing.sm
    public static let paddingM: CGFloat = CrestSpacing.md
    public static let paddingL: CGFloat = CrestSpacing.lg

    public static let radiusS: CGFloat = CrestRadius.sm
    public static let radiusM: CGFloat = CrestRadius.md
    public static let radiusL: CGFloat = CrestRadius.lg
    public static let radiusXL: CGFloat = CrestRadius.xl

    public static let screenHorizontalPadding: CGFloat = CrestSpacing.lg
}
