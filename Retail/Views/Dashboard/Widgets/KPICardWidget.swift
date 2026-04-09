// KPICardWidget.swift
// Retail Store Management System

import SwiftUI

struct KPICardWidget: View {
    let card: KPICard
    @Environment(\.appConfiguration) private var config

    var body: some View {
        RSMSCard {
            HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    Text(card.title)
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.textSecondary)

                    KPIMetricView(value: card.value, delta: card.delta, trend: card.trend)

                    if let sub = card.subtitle {
                        Text(sub)
                            .font(AppTheme.Typography.micro)
                            .foregroundStyle(AppTheme.Colors.textTertiary)
                    }
                }

                Spacer()

                ZStack {
                    RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                        .fill(AppTheme.Colors.accentBlueLight)
                        .frame(width: 36, height: 36)

                    Image(systemName: card.sfSymbol)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppTheme.Colors.accentBlue)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 85, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}
