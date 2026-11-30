//
//  TypographyTokens.swift
//  Crest
//
//  Typography system pairing tight SF Pro Display titles,
//  Condensed athletic numerals, and Monospaced telemetry labels.
//  Preserves Dynamic Type across all text styles (AGENTS.md Rule 18).
//

import SwiftUI

public extension Font {
    enum Crest {
        /// Hero CP display counter — condensed athletic presence + tabular alignment
        public static let titleHero = Font.system(.largeTitle, design: .default, weight: .heavy)
            .width(.condensed)

        /// Primary screen titles
        public static let titleLarge = Font.system(.largeTitle, design: .default, weight: .bold)

        /// Section / major headers
        public static let titleMedium = Font.system(.title, design: .default, weight: .bold)

        /// Card & sheet headers
        public static let titleSmall = Font.system(.title2, design: .default, weight: .semibold)

        /// List row titles & primary CTAs
        public static let headline = Font.system(.headline, design: .default, weight: .semibold)

        /// Primary body copy
        public static let body = Font.system(.body, design: .default, weight: .regular)

        /// Secondary body / subheaders
        public static let bodySmall = Font.system(.subheadline, design: .default, weight: .regular)

        /// Metadata, eyebrows & labels
        public static let caption = Font.system(.caption, design: .default, weight: .medium)

        /// Footnotes & compact telemetry
        public static let captionSmall = Font.system(.caption2, design: .default, weight: .regular)

        // MARK: - Athletic & Telemetry Tokens
        /// Animated CP dial counter (condensed athletic width + monospaced digits)
        public static let cpCounter = Font.system(.largeTitle, design: .default, weight: .heavy)
            .width(.condensed)
            .monospacedDigit()

        /// Big athletic stat / Quick Log number
        public static let athleticMetric = Font.system(.title2, design: .default, weight: .heavy)
            .width(.condensed)
            .monospacedDigit()

        /// Inline CP numbers in tables & badges
        public static let cpInline = Font.system(.subheadline, design: .monospaced, weight: .bold)

        /// Leaderboard ranks
        public static let rankNumber = Font.system(.subheadline, design: .monospaced, weight: .bold)

        /// Monospaced telemetry eyebrow label
        public static let telemetry = Font.system(.caption2, design: .monospaced, weight: .semibold)
    }
}

// MARK: - Direct Typography Token Aliases
public enum TypographyTokens {
    public static let largeTitle = Font.Crest.titleHero
    public static let title1 = Font.Crest.titleLarge
    public static let title2 = Font.Crest.titleMedium
    public static let titleSmall = Font.Crest.titleSmall
    public static let headline = Font.Crest.headline
    public static let body = Font.Crest.body
    public static let subheadline = Font.Crest.bodySmall
    public static let caption1 = Font.Crest.caption
    public static let caption2 = Font.Crest.captionSmall
    public static let telemetry = Font.Crest.telemetry
    public static let cpInline = Font.Crest.cpInline
    public static let athleticMetric = Font.Crest.athleticMetric
}
