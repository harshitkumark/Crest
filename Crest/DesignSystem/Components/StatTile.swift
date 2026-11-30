//
//  StatTile.swift
//  Crest
//
//  Minimalist bento metric tile with label-first hierarchy and condensed tabular values.
//

import SwiftUI

public struct StatTile: View {
    public let icon: String
    public let value: String
    public let label: String
    public let valueColor: Color

    public init(
        icon: String,
        value: String,
        label: String,
        valueColor: Color = Color.CrestText.primary
    ) {
        self.icon = icon
        self.value = value
        self.label = label
        self.valueColor = valueColor
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: CrestSpacing.xs) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(valueColor)
                    .accessibilityHidden(true)

                Text(label)
                    .font(Font.Crest.caption)
                    .foregroundStyle(Color.CrestText.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 2)

            Text(value)
                .font(Font.Crest.athleticMetric)
                .foregroundStyle(Color.CrestText.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .padding(CrestSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .crestCardStyle(cornerRadius: CrestRadius.lg)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}

#Preview {
    HStack(spacing: 12) {
        StatTile(icon: "figure.run", value: "42.5 km", label: "This Week", valueColor: Color.CrestAccent.soft)
        StatTile(icon: "flame.fill", value: "1,420", label: "CP Earned", valueColor: Color.CrestAccent.primary)
        StatTile(icon: "trophy.fill", value: "#14", label: "City Rank", valueColor: Color.CrestRank.gold)
    }
    .padding()
    .background(Color.CrestBackground.primary)
    .preferredColorScheme(.dark)
}
