// PersonalAppointmentWidget.swift
// Retail Store Management System

import SwiftUI

struct PersonalAppointmentWidget: View {
    let appointments: [AppointmentRecord]

    private var todayAppts: [AppointmentRecord] {
        appointments
            .filter { $0.scheduledAt.isToday }
            .sorted { $0.scheduledAt < $1.scheduledAt }
    }

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                SectionHeader(title: "Today's Schedule",
                              actionLabel: "Full Calendar",
                              onAction: {})

                if todayAppts.isEmpty {
                    EmptyStateView(
                        sfSymbol: "calendar",
                        title: "No appointments today",
                        subtitle: "Your schedule is clear."
                    )
                    .padding(.vertical, -AppTheme.Spacing.xl)
                } else {
                    VStack(spacing: AppTheme.Spacing.sm) {
                        ForEach(todayAppts) { appt in
                            PersonalAppointmentRow(appt: appt)
                            if appt.id != todayAppts.last?.id {
                                Divider().padding(.leading, 50)
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct PersonalAppointmentRow: View {
    let appt: AppointmentRecord

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            // Time column
            VStack(spacing: 1) {
                Text(appt.scheduledAt.shortTimeString)
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundStyle(AppTheme.Colors.accentBlue)
            }
            .frame(width: 42, alignment: .leading)

            // Vertical bar
            RoundedRectangle(cornerRadius: 2)
                .fill(appt.status.color.opacity(0.4))
                .frame(width: 3, height: 32)

            // Detail
            VStack(alignment: .leading, spacing: 2) {
                Text(appt.clientName)
                    .font(AppTheme.Typography.bodyMedium)
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                Text(appt.appointmentType)
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            Spacer()

            StatusBadge.appointmentStatus(appt.status)
        }
    }
}
