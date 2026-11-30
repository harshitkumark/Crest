//
//  ColorTokens.swift
//  Crest
//
//  Design System Color Tokens — Deep Obsidian, Architectural Surface & Burnt Ember.
//  Calibrated for crisp OLED depth and high-contrast athletic telemetry.
//

import SwiftUI

public extension Color {
    // MARK: - Hex Initializer
    init(hex: String, opacity: Double = 1.0) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: opacity
        )
    }

    // Helper for dynamic dark/light colors
    private static func dynamicColor(lightHex: String, darkHex: String) -> Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .light
                ? UIColor(Color(hex: lightHex))
                : UIColor(Color(hex: darkHex))
        })
    }

    private static func dynamicColor(light: Color, dark: Color) -> Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .light
                ? UIColor(light)
                : UIColor(dark)
        })
    }

    // MARK: - Core Palette (Deep Obsidian & Architectural Surface)
    enum CrestBackground {
        public static let primary = Color.dynamicColor(lightHex: "F6F5F3", darkHex: "09090B")
        public static let secondary = Color.dynamicColor(lightHex: "FFFFFF", darkHex: "111115")
        public static let tertiary = Color.dynamicColor(lightHex: "ECEAE6", darkHex: "18181E")
        public static let elevated = Color.dynamicColor(lightHex: "FFFFFF", darkHex: "202028")
    }

    enum CrestText {
        public static let primary = Color.dynamicColor(lightHex: "141316", darkHex: "F5F4F1")
        public static let secondary = Color.dynamicColor(lightHex: "66646B", darkHex: "9A99A2")
        public static let tertiary = Color.dynamicColor(lightHex: "99979E", darkHex: "64636C")
        public static let inverse = Color.dynamicColor(lightHex: "FFFFFF", darkHex: "09090B")
    }

    enum CrestBorder {
        public static let `default` = Color.dynamicColor(
            light: Color(hex: "141316", opacity: 0.09),
            dark: Color.white.opacity(0.09)
        )
        public static let subtle = Color.dynamicColor(
            light: Color(hex: "141316", opacity: 0.06),
            dark: Color.white.opacity(0.06)
        )
        public static let specularTop = Color.dynamicColor(
            light: Color.white.opacity(0.90),
            dark: Color.white.opacity(0.14)
        )
        public static let specularBottom = Color.dynamicColor(
            light: Color(hex: "141316", opacity: 0.06),
            dark: Color.white.opacity(0.03)
        )
    }

    // MARK: - Accents (Burnt Ember & Warm Amber Highlight)
    enum CrestAccent {
        /// Burnt Ember: active progress, streaks, focus cues
        public static let primary = Color.dynamicColor(lightHex: "E05218", darkHex: "FF6B2B")
        /// Warm Ember Highlight for rank badges, deltas, and telemetry emphasis
        public static let soft = Color.dynamicColor(lightHex: "EA6A35", darkHex: "FF905C")
        /// Muted Ember tint for pills, selected surfaces, subtle glow
        public static let primaryMuted = Color.dynamicColor(
            light: Color(hex: "E05218", opacity: 0.12),
            dark: Color(hex: "FF6B2B", opacity: 0.15)
        )
        /// Secondary accent harmonized with warm ember family
        public static let secondary = Color.dynamicColor(lightHex: "B84A24", darkHex: "FF905C")
        /// High-contrast Bone White CTA fill in Dark Mode / Deep Charcoal in Light Mode
        public static let boneCTA = Color.dynamicColor(lightHex: "141316", darkHex: "F5F4F1")
        /// Disabled CTA fill with legible ink contrast
        public static let disabledSurface = Color.dynamicColor(lightHex: "E3E1DC", darkHex: "1B1B20")
        public static let disabledText = Color.dynamicColor(lightHex: "9A989E", darkHex: "6C6B74")
    }

    // MARK: - Semantic Colors
    enum CrestSemantic {
        /// Calm Mint exclusively for 100% completed goals, verified status, upward rank delta
        public static let success = Color.dynamicColor(lightHex: "129E5E", darkHex: "45C486")
        /// Warm Sandstone Amber for caution / cooldowns / rewards
        public static let warning = Color.dynamicColor(lightHex: "D9822B", darkHex: "F0A04B")
        /// Muted Coral Crimson for errors / downward delta / destructive actions
        public static let error = Color.dynamicColor(lightHex: "DC2626", darkHex: "F05A6E")
        /// Cool Slate for informational state
        public static let info = Color.dynamicColor(lightHex: "475569", darkHex: "8E99A8")
    }

    // MARK: - Leaderboard Tier Colors
    enum CrestRank {
        public static let gold = Color.dynamicColor(lightHex: "C9971E", darkHex: "E6B84C")
        public static let silver = Color.dynamicColor(lightHex: "7E828C", darkHex: "B8B8C2")
        public static let bronze = Color.dynamicColor(lightHex: "A66942", darkHex: "C4845C")
        public static let elite = Color.CrestAccent.soft
    }
}

// MARK: - Gradients
public enum CrestGradient {
    /// Active effort gradient (Velvet Terracotta → Soft Copper)
    public static let accent = LinearGradient(
        colors: [Color.CrestAccent.primary, Color.CrestAccent.soft],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Streak & peak effort gradient
    public static let fire = LinearGradient(
        colors: [Color.CrestAccent.primary, Color(hex: "FFB074")],
        startPoint: .bottom,
        endPoint: .top
    )

    /// Subtle elevated obsidian surface sheen
    public static let card = LinearGradient(
        colors: [Color.CrestBackground.elevated.opacity(0.75), Color.CrestBackground.secondary],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Rank 1 warmth gradient
    public static let rank = LinearGradient(
        colors: [Color.CrestRank.gold, Color.CrestAccent.primary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Directional top-edge hairline lighting gradient for borders
    public static let specularBorder = LinearGradient(
        colors: [Color.CrestBorder.specularTop, Color.CrestBorder.specularBottom],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Direct Token Aliases (Backwards-compatible across existing views/models)
public enum ColorTokens {
    public static let backgroundPrimary = Color.CrestBackground.primary
    public static let backgroundSecondary = Color.CrestBackground.secondary
    public static let backgroundTertiary = Color.CrestBackground.tertiary
    public static let surfaceElevated = Color.CrestBackground.elevated
    public static let textPrimary = Color.CrestText.primary
    public static let textSecondary = Color.CrestText.secondary
    public static let textTertiary = Color.CrestText.tertiary
    public static let textInverse = Color.CrestText.inverse
    public static let borderDefault = Color.CrestBorder.default
    public static let borderSubtle = Color.CrestBorder.subtle

    // Cohesive Terracotta/Copper Palette Aliases
    public static let terracotta = Color.CrestAccent.primary
    public static let softCopper = Color.CrestAccent.soft
    public static let boneCTA = Color.CrestAccent.boneCTA

    // Legacy token names preserved and mapped cleanly to the new palette
    public static let electricCyan = Color.CrestAccent.primary
    public static let neonPurple = Color.CrestAccent.soft
    public static let neonGreen = Color.CrestSemantic.success
    public static let neonYellow = Color.CrestSemantic.warning
    public static let neonOrange = Color.CrestAccent.primary
    public static let neonRed = Color.CrestSemantic.error
}
