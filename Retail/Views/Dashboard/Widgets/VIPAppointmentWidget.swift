// VIPAppointmentWidget.swift
// Retail Store Management System

import SwiftUI

struct VIPAppointmentWidget: View {
    let appointments: [AppointmentRecord]
    let clients: [Client]

    private var todaysVIPAppts: [AppointmentRecord] {
        appointments
            .filter { $0.scheduledAt.isToday }
            .sorted { $0.scheduledAt < $1.scheduledAt }
            .prefix(3)
            .map { $0 }
    }

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                SectionHeader(title: "VIP Appointments Today",
                              actionLabel: todaysVIPAppts.isEmpty ? nil : "View All",
                              onAction: {})

                if todaysVIPAppts.isEmpty {
                    HStack {
                        Spacer()
                        Text("No VIP appointments today")
                            .font(AppTheme.Typography.caption)
                            .foregroundStyle(AppTheme.Colors.textTertiary)
                            .padding(.vertical, AppTheme.Spacing.sm)
                        Spacer()
                    }
                } else {
                    VStack(spacing: AppTheme.Spacing.sm) {
                        ForEach(todaysVIPAppts) { appt in
                            VIPAppointmentRow(appt: appt, client: clients.first { $0.id == appt.clientId })
                            if appt.id != todaysVIPAppts.last?.id {
                                Divider()
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct VIPAppointmentRow: View {
    let appt: AppointmentRecord
    let client: Client?

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            AvatarView(
                initials: appt.clientName.initials,
                size: 38,
                backgroundColor: (client?.tier.backgroundColor) ?? AppTheme.Colors.accentBlueLight,
                textColor: (client?.tier.color) ?? AppTheme.Colors.accentBlue
            )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: AppTheme.Spacing.xs) {
                    Text(appt.clientName)
                        .font(AppTheme.Typography.bodyMedium)
                        .foregroundStyle(AppTheme.Colors.textPrimary)

                    if let tier = client?.tier {
                        StatusBadge.tier(tier)
                    }
                }

                Text(appt.appointmentType)
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            Spacer()

            Text(appt.scheduledAt.shortTimeString)
                .font(AppTheme.Typography.captionMedium)
                .foregroundStyle(AppTheme.Colors.textTertiary)
        }
    }
}
