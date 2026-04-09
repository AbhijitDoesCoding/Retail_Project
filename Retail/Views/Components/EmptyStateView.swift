// EmptyStateView.swift
// Retail Store Management System

import SwiftUI

struct EmptyStateView: View {
    let sfSymbol: String
    let title: String
    let subtitle: String
    var actionLabel: String? = nil
    var onAction: (() -> Void)? = nil

    @State private var appeared = false

    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: sfSymbol)
                .font(.system(size: 48, weight: .thin))
                .foregroundStyle(AppTheme.Colors.textTertiary)
                .scaleEffect(appeared ? 1 : 0.7)
                .opacity(appeared ? 1 : 0)

            VStack(spacing: AppTheme.Spacing.xs) {
                Text(title)
                    .font(AppTheme.Typography.subheadline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(AppTheme.Typography.body)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 8)

            if let label = actionLabel, let action = onAction {
                Button(action: action) {
                    Text(label)
                        .font(AppTheme.Typography.bodyMedium)
                        .foregroundStyle(AppTheme.Colors.textInverted)
                        .padding(.horizontal, AppTheme.Spacing.lg)
                        .padding(.vertical, AppTheme.Spacing.sm)
                        .background(AppTheme.Colors.accentBlue)
                        .clipShape(Capsule())
                }
                .opacity(appeared ? 1 : 0)
            }
        }
        .padding(AppTheme.Spacing.xxl)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                appeared = true
            }
        }
    }
}

#Preview {
    EmptyStateView(
        sfSymbol: "calendar.badge.exclamationmark",
        title: "No Appointments Today",
        subtitle: "Your schedule is clear. Tap + to add a new appointment.",
        actionLabel: "Add Appointment",
        onAction: {}
    )
}
