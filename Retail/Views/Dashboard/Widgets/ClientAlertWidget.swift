// ClientAlertWidget.swift
// Retail Store Management System

import SwiftUI

struct ClientAlertWidget: View {
    let alerts: [(client: Client, alertMessage: String)]

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                SectionHeader(title: "Client Alerts", actionLabel: "View All", onAction: {})

                if alerts.isEmpty {
                    Text("No client alerts at this time.")
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                        .padding(.vertical, AppTheme.Spacing.xs)
                } else {
                    VStack(spacing: AppTheme.Spacing.sm) {
                        ForEach(Array(alerts.prefix(3).enumerated()), id: \.offset) { index, pair in
                            ClientAlertRow(client: pair.client, message: pair.alertMessage)
                            if index < min(alerts.count, 3) - 1 {
                                Divider()
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct ClientAlertRow: View {
    let client: Client
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
            AvatarView(
                initials: client.initials,
                size: 36,
                backgroundColor: client.tier.backgroundColor,
                textColor: client.tier.color
            )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: AppTheme.Spacing.xs) {
                    Text(client.name)
                        .font(AppTheme.Typography.bodyMedium)
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                    StatusBadge.tier(client.tier)
                }

                Text(message)
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .lineLimit(2)
            }
        }
    }
}
