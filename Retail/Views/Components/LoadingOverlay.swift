// LoadingOverlay.swift
// Retail Store Management System

import SwiftUI

struct LoadingOverlay: View {
    var message: String = "Loading…"

    var body: some View {
        ZStack {
            Color.black.opacity(0.18)
                .ignoresSafeArea()

            VStack(spacing: AppTheme.Spacing.md) {
                ProgressView()
                    .progressViewStyle(.circular)
                    .scaleEffect(1.2)
                    .tint(AppTheme.Colors.accentBlue)

                Text(message)
                    .font(AppTheme.Typography.captionMedium)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }
            .padding(AppTheme.Spacing.xl)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous))
            .shadow(color: AppTheme.Shadow.strong.color, radius: AppTheme.Shadow.strong.radius, y: AppTheme.Shadow.strong.y)
        }
    }
}

#Preview {
    LoadingOverlay(message: "Processing payment…")
}
