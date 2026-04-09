// SalesTargetWidget.swift
// Retail Store Management System

import SwiftUI

struct SalesTargetWidget: View {
    let target: SalesTarget
    @Environment(\.appConfiguration) private var config
    @State private var animatedProgress: Double = 0

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                SectionHeader(title: "Monthly Sales Target")

                HStack(alignment: .center, spacing: AppTheme.Spacing.lg) {
                    // Circular progress ring
                    ZStack {
                        Circle()
                            .stroke(AppTheme.Colors.backgroundTertiary, lineWidth: 10)
                            .frame(width: 80, height: 80)

                        Circle()
                            .trim(from: 0, to: animatedProgress / 100)
                            .stroke(
                                progressColor,
                                style: StrokeStyle(lineWidth: 10, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .frame(width: 80, height: 80)
                            .animation(.spring(response: 1.2, dampingFraction: 0.7), value: animatedProgress)

                        Text("\(Int(animatedProgress))%")
                            .font(.system(size: 15, weight: .bold, design: .default))
                            .foregroundStyle(AppTheme.Colors.textPrimary)
                    }

                    // Stats
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        statRow(label: "Actual", value: target.actualAmount.currencyFormatted(symbol: config.currencySymbol), color: AppTheme.Colors.textPrimary)
                        statRow(label: "Target", value: target.targetAmount.currencyFormatted(symbol: config.currencySymbol), color: AppTheme.Colors.textSecondary)

                        let remaining = target.targetAmount - target.actualAmount
                        if remaining > 0 {
                            statRow(label: "Remaining", value: remaining.currencyFormatted(symbol: config.currencySymbol), color: AppTheme.Colors.warning)
                        }
                    }
                }
            }
        }
        .onAppear {
            animatedProgress = target.completionPercent
        }
    }

    private var progressColor: Color {
        let p = target.completionPercent
        if p >= 90 { return AppTheme.Colors.success }
        if p >= 60 { return AppTheme.Colors.accentBlue }
        return AppTheme.Colors.warning
    }

    private func statRow(label: String, value: String, color: Color) -> some View {
        HStack {
            Text(label)
                .font(AppTheme.Typography.captionMedium)
                .foregroundStyle(AppTheme.Colors.textTertiary)
            Spacer()
            Text(value)
                .font(AppTheme.Typography.bodyMedium)
                .foregroundStyle(color)
        }
    }
}
