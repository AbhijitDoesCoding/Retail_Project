// KPIMetricView.swift
// Retail Store Management System

import SwiftUI

struct KPIMetricView: View {
    let value: String
    let delta: String
    let trend: TrendDirection
    var valueFont: Font = AppTheme.Typography.displayMedium
    var animate: Bool = true

    @State private var appeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(valueFont)
                .fontWeight(.bold)
                .foregroundStyle(AppTheme.Colors.textPrimary)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 8)

            HStack(spacing: 4) {
                Image(systemName: trend.sfSymbol)
                    .font(.system(size: 11, weight: .semibold))
                Text(delta)
                    .font(AppTheme.Typography.captionMedium)
            }
            .foregroundStyle(trend.color)
            .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            guard animate else { appeared = true; return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.15)) {
                appeared = true
            }
        }
    }
}

#Preview {
    KPIMetricView(value: "€48,200", delta: "+6.2%", trend: .up)
        .padding()
}
