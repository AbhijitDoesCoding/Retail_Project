// SectionHeader.swift
// Retail Store Management System

import SwiftUI

struct SectionHeader: View {
    let title: String
    var actionLabel: String? = nil
    var onAction: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title.uppercased())
                .font(AppTheme.Typography.micro)
                .foregroundStyle(AppTheme.Colors.textTertiary)
                .kerning(0.8)

            Spacer()

            if let label = actionLabel, let action = onAction {
                Button(action: action) {
                    Text(label)
                        .font(AppTheme.Typography.captionMedium)
                        .foregroundStyle(AppTheme.Colors.accentBlue)
                }
            }
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        SectionHeader(title: "Today's Metrics")
        SectionHeader(title: "Staff on Shift", actionLabel: "See All", onAction: {})
    }
    .screenPadding()
}
