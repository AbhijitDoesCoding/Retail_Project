// CommissionGoalWidget.swift
// Retail Store Management System

import SwiftUI

struct CommissionGoalWidget: View {
    let cards: [KPICard]
    @Environment(\.appConfiguration) private var config
    @State private var animatedProgress: Double = 0

    // Pull the "Monthly Goal" card if available
    private var goalCard: KPICard? {
        cards.first { $0.title.contains("Goal") || $0.title.contains("Commission") }
    }

    // Parse percent from value string ("62%" → 0.62)
    private var goalProgress: Double {
        let str = goalCard?.value ?? "0%"
        let num = str.replacingOccurrences(of: "%", with: "")
        return (Double(num) ?? 0) / 100
    }

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                SectionHeader(title: "Personal Sales Goal")

                HStack(alignment: .bottom, spacing: AppTheme.Spacing.lg) {
                    // Bar chart
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(AppTheme.Colors.backgroundTertiary)
                                .frame(width: 16, height: 80)

                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(AppTheme.Colors.accentBlue)
                                .frame(width: 16, height: max(4, 80 * animatedProgress))
                                .animation(.spring(response: 1.0, dampingFraction: 0.7), value: animatedProgress)
                        }

                        Text("Goal")
                            .font(AppTheme.Typography.micro)
                            .foregroundStyle(AppTheme.Colors.textTertiary)
                    }

                    // Stats
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        ForEach(cards.prefix(3)) { card in
                            HStack {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(card.title)
                                        .font(AppTheme.Typography.micro)
                                        .foregroundStyle(AppTheme.Colors.textTertiary)
                                    Text(card.value)
                                        .font(AppTheme.Typography.bodyMedium)
                                        .foregroundStyle(AppTheme.Colors.textPrimary)
                                }
                                Spacer()
                                HStack(spacing: 2) {
                                    Image(systemName: card.trend.sfSymbol)
                                        .font(.system(size: 9))
                                    Text(card.delta)
                                        .font(AppTheme.Typography.micro)
                                }
                                .foregroundStyle(card.trend.color)
                            }
                        }
                    }
                }

                // Progress bar
                VStack(alignment: .leading, spacing: 4) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(AppTheme.Colors.backgroundTertiary)
                                .frame(height: 6)

                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(AppTheme.Colors.accentBlue)
                                .frame(width: geo.size.width * animatedProgress, height: 6)
                                .animation(.spring(response: 1.0, dampingFraction: 0.7), value: animatedProgress)
                        }
                    }
                    .frame(height: 6)

                    Text("\(Int(animatedProgress * 100))% of monthly goal achieved")
                        .font(AppTheme.Typography.micro)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                }
            }
        }
        .onAppear {
            animatedProgress = goalProgress
        }
    }
}
